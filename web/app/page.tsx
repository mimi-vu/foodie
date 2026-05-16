import Link from "next/link";
import { fetchPlaces, fetchSavedIds, fetchMe } from "@/lib/api";
import { PlaceCarousel } from "@/components/PlaceCarousel";
import { ButtonLink } from "@/components/ui/Button";
import { SearchBar } from "@/components/SearchBar";

export const revalidate = 60;

export default async function Home() {
  const me = await fetchMe();
  const places = await fetchPlaces();
  const savedIdsList = me ? await fetchSavedIds() : [];
  const savedIds = new Set(savedIdsList);

  const trending = places.slice().sort((a, b) => b.trendScore - a.trendScore);
  const quick = trending.filter((p) => p.priceTier <= 2).slice(0, 10);
  const dateNight = trending
    .filter((p) => p.priceTier >= 3 || p.rating >= 4.7)
    .slice(0, 10);
  const mostFilmed = places
    .slice()
    .sort((a, b) => b.socialMentions - a.socialMentions)
    .slice(0, 10);

  return (
    <>
      {/* HERO */}
      <section className="relative overflow-hidden">
        <div className="mx-auto max-w-7xl px-5 md:px-8 pt-16 pb-10 md:pt-24 md:pb-16">
          <div className="max-w-3xl animate-fadeup">
            <div className="eyebrow">Sydney · curated this week</div>
            <h1 className="display mt-5 text-[44px] leading-[1.02] md:text-[78px] md:leading-[0.98]">
              The restaurants <em className="not-italic text-accent">going viral</em>
              <br className="hidden md:block" /> in your city, mapped.
            </h1>
            <p className="mt-7 text-ink-700 text-lg md:text-xl max-w-2xl leading-relaxed">
              Foodie watches the TikToks, Reels and Shorts being filmed in restaurants
              right now, then maps them so you can taste what everyone is filming.
            </p>
            <div className="mt-9 max-w-2xl">
              <SearchBar />
            </div>
            <div className="mt-6 flex flex-wrap items-center gap-3 text-sm text-ink-500">
              <span>Popular:</span>
              {[
                "ramen",
                "pizza",
                "natural wine",
                "khao soi",
                "brunch",
                "oysters",
              ].map((q) => (
                <Link
                  key={q}
                  href={`/search?q=${encodeURIComponent(q)}`}
                  className="px-3 py-1 rounded-full border hairline hover:bg-ink-100 transition-colors"
                >
                  {q}
                </Link>
              ))}
            </div>
          </div>
        </div>

        <div className="mx-auto max-w-7xl px-5 md:px-8 grid grid-cols-3 gap-3 md:gap-5">
          {trending.slice(0, 3).map((p) => (
            <Link
              key={p.id}
              href={`/place/${p.id}`}
              className="relative aspect-[3/4] md:aspect-[4/5] rounded-2xl overflow-hidden bg-ink-100 group"
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src={p.heroImageURL}
                alt={p.name}
                className="absolute inset-0 w-full h-full object-cover group-hover:scale-[1.04] transition-transform duration-700"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-black/0 to-black/0" />
              <div className="absolute inset-x-0 bottom-0 p-4 md:p-5 text-white">
                <div className="text-[10px] tracking-[0.14em] uppercase opacity-80">
                  {p.neighborhood}
                </div>
                <div className="display text-xl md:text-2xl mt-1">{p.name}</div>
              </div>
            </Link>
          ))}
        </div>
      </section>

      <PlaceCarousel
        title="Trending in Sydney"
        subtitle="On everyone's grid this week."
        places={trending}
        savedIds={savedIds}
      />
      <PlaceCarousel
        title="Most filmed"
        subtitle="Stacked with creator coverage."
        places={mostFilmed}
        savedIds={savedIds}
      />
      <PlaceCarousel
        title="Quick bites under $20"
        subtitle="In and out, no commitment."
        places={quick}
        savedIds={savedIds}
      />
      <PlaceCarousel
        title="Date night"
        subtitle="Highly rated, low-lit."
        places={dateNight}
        savedIds={savedIds}
      />

      {/* BUSINESS CTA */}
      <section className="mt-28">
        <div className="mx-auto max-w-7xl px-5 md:px-8">
          <div className="relative overflow-hidden rounded-3xl bg-ink-900 text-cream px-8 py-14 md:px-14 md:py-20">
            <div className="grid md:grid-cols-2 gap-10 items-center">
              <div>
                <div className="eyebrow text-cream/60">For restaurants</div>
                <h3 className="display mt-3 text-4xl md:text-5xl leading-[1.05]">
                  Own your story on Foodie.
                </h3>
                <p className="mt-5 text-cream/80 text-lg leading-relaxed max-w-md">
                  Claim your place, edit your menu, and feature your hero reel
                  to climb the carousels diners actually look at.
                </p>
                <div className="mt-7 flex flex-wrap gap-3">
                  <ButtonLink href="/business" variant="accent" size="lg">
                    See pricing
                  </ButtonLink>
                  <ButtonLink
                    href="/business/signup"
                    variant="outline"
                    size="lg"
                    className="border-cream/30 text-cream hover:bg-cream/10"
                  >
                    Get listed free
                  </ButtonLink>
                </div>
              </div>
              <ul className="grid grid-cols-2 gap-y-6 gap-x-8 text-cream/85">
                <Stat label="Avg lift in saves for featured spots" value="3.2×" />
                <Stat label="Active foodie creators in Sydney" value="1,200+" />
                <Stat label="Reels indexed this month" value="48k" />
                <Stat label="Avg time to first save after launch" value="< 24h" />
              </ul>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}

function Stat({ value, label }: { value: string; label: string }) {
  return (
    <li>
      <div className="display text-3xl md:text-4xl">{value}</div>
      <div className="mt-1 text-sm text-cream/60 max-w-[14ch]">{label}</div>
    </li>
  );
}
