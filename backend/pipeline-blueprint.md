# Ingestion pipeline blueprint

> Companion doc to the live API. This describes how a real
> social-video → structured-place pipeline would replace the
> hand-curated seed data in `seed_data/mock_places.json`.

```
                   ┌──────────────────────┐
   user submits ─► │  /v1/submissions     │── enqueue ──┐
   curator pastes  │  (POST URL)          │             │
                   └──────────────────────┘             ▼
                   ┌──────────────────────┐    ┌────────────────────┐
   tiktok research │  discovery_worker.py │──► │ Redis / SQS queue  │
   API (optional)  └──────────────────────┘    └─────────┬──────────┘
                                                         │
                          ┌──────────────────────────────┼──────────────┐
                          ▼                              ▼              ▼
                ┌──────────────────┐           ┌──────────────────┐
                │ ingest_video.py  │  per video│ resolve_place.py │
                │ (yt-dlp+ffmpeg+  │──────────►│ (Google Places)  │
                │  Whisper+GPT-4o) │           └────────┬─────────┘
                └────────┬─────────┘                    │
                         │                              ▼
                         │                    ┌──────────────────┐
                         └───────────────────►│   Postgres       │
                                              │  places/reels/   │
                                              │     dishes       │
                                              └────────┬─────────┘
                                                       │
                                              ┌────────▼─────────┐
                                              │   FastAPI        │
                                              │  (this folder!)  │
                                              └──────────────────┘
                                                       │
                                                       ▼
                                                iOS / Web clients
```

## 1. Discovery: how videos enter the queue

Three lawful sources in order of robustness:

### 1a. User submissions (always-on, free, lawful)
Share-sheet from TikTok/Instagram → URL → `POST /v1/submissions` → enqueue.

### 1b. TikTok Research API (free, requires approval)
- Apply: <https://developers.tiktok.com/products/research-api/>
- Eligible: academics / non-profits in US/EEA; some companies approved for
  "public-interest research".
- Returns video URLs, view counts, transcripts. Query by hashtag, location, or
  username.

### 1c. Instagram Graph API hashtag search
- Business / creator accounts only. Limited to 30 unique hashtags per 7 days.

### 1d. Last resort: scrapers
Apify / Bright Data / ScrapeCreators sell TikTok/Instagram scraping at
$0.20–1.00 / 1k videos. Violates platform ToS — carries account-ban,
takedown, and civil-suit risk (cf. *Meta v. BrandTotal*, 2022). Avoid for v1.

## 2. Ingestion: video → structured JSON

`ingest_video.py` (sketched) takes one video URL and yields one
`PlaceCandidate` JSON blob.

Cost at OpenAI Nov 2025 list prices:

| Step | Tool | Cost / 30s video |
|---|---|---|
| Download | yt-dlp | $0 |
| Frame extract | ffmpeg | $0 |
| Transcribe | Whisper API | ~$0.003 |
| Vision (5 frames) | gpt-4o-mini | ~$0.005 |
| Structured extract | gpt-4o | ~$0.015 |
| **Total** | | **~$0.023 / video** |

### `ingest_video.py` (skeleton)

```python
"""Skeleton ingestion worker. Run with: python ingest_video.py <url>"""
from openai import OpenAI
from pydantic import BaseModel, Field
from pathlib import Path
import subprocess, tempfile, base64, sys

client = OpenAI()


class Dish(BaseModel):
    name: str
    description: str | None = None
    price_text: str | None = None
    praise_quote: str | None = None
    recommendation_strength: int = Field(ge=1, le=5)


class PlaceCandidate(BaseModel):
    name: str
    claimed_address: str | None = None
    city_hint: str | None = None
    cuisines: list[str]
    price_tier_guess: int = Field(ge=1, le=4)
    vibe_tags: list[str]
    overall_summary: str
    sentiment: str
    dishes: list[Dish]


def download(url, work):
    subprocess.check_call(["yt-dlp", "-f", "mp4", "-o", str(work / "video.%(ext)s"), url])
    return next(work.glob("video.*"))


def extract_audio_and_frames(video, work, n=5):
    audio = work / "audio.mp3"
    subprocess.check_call(["ffmpeg", "-y", "-i", str(video), "-vn", "-acodec", "libmp3lame", str(audio)])
    subprocess.check_call(["ffmpeg", "-y", "-i", str(video),
                           "-vf", r"select='not(mod(n\,30))',scale=720:-1",
                           "-vsync", "vfr", str(work / "frame_%03d.jpg")])
    frames = sorted(work.glob("frame_*.jpg"))
    return audio, frames[:: max(1, len(frames) // n)][:n]


def transcribe(audio):
    return client.audio.transcriptions.create(model="whisper-1", file=audio.open("rb")).text


def describe(frames):
    imgs = [{"type": "image_url",
             "image_url": {"url": f"data:image/jpeg;base64,{base64.b64encode(p.read_bytes()).decode()}"}}
            for p in frames]
    r = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "user", "content": [{"type": "text",
            "text": "List dishes visible, signage text, vibe. 2-3 sentences."}, *imgs]}])
    return r.choices[0].message.content


def extract(transcript, vision):
    r = client.chat.completions.parse(
        model="gpt-4o",
        messages=[{"role": "system",
                   "content": "Extract a PlaceCandidate. If venue name is uncertain, return name='UNKNOWN'."},
                  {"role": "user", "content": f"TRANSCRIPT:\n{transcript}\n\nVISION:\n{vision}"}],
        response_format=PlaceCandidate)
    return r.choices[0].message.parsed


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        w = Path(tmp)
        v = download(sys.argv[1], w)
        a, f = extract_audio_and_frames(v, w)
        print(extract(transcribe(a), describe(f)).model_dump_json(indent=2))
```

## 3. Resolving the place

```python
import os, requests

KEY = os.environ["GOOGLE_MAPS_API_KEY"]
GMAPS = "https://places.googleapis.com/v1/places:searchText"

def resolve(name: str, city: str):
    r = requests.post(GMAPS, json={"textQuery": f"{name} {city}", "maxResultCount": 1},
        headers={"X-Goog-Api-Key": KEY,
                 "X-Goog-FieldMask": "places.id,places.displayName,places.formattedAddress,"
                                     "places.location,places.priceLevel,places.rating,"
                                     "places.regularOpeningHours"})
    return (r.json().get("places") or [None])[0]
```

Cluster by `place_id`. Two candidates resolving to the same id belong to the
same `Place` record.

## 4. Trend score

Nightly job:

```sql
UPDATE places p SET trend_score = sub.score FROM (
  SELECT place_id,
         LEAST(100, ROUND(SUM(LN(GREATEST(view_count,1)) *
           EXP(-EXTRACT(EPOCH FROM (now() - posted_at)) / (14*86400))) * 6))
  FROM reels GROUP BY place_id
) sub WHERE p.id = sub.place_id;
```

Time-decayed sum of view counts — this week's viral spots rise, last year's hype
sinks naturally.

## 5. ROI order

1. Stand up the API in `backend/` (already done — that's this folder).
2. Hand-pick 50 Sydney TikToks → seed DB.
3. Ship the iOS app pointing at the API.
4. Build the "Submit a Reel" share extension — users feed the queue for free.
5. Apply for TikTok Research API while you do all of the above.
6. Replace mock player with a `WKWebView` over the official oEmbed iframe.
7. Personalised "for you" ranking on top of the current `trend_score`.
