import { notFound } from "next/navigation";
import Link from "next/link";
import { fetchPlace, fetchMe, fetchSavedIds } from "@/lib/api";
import { Badge } from "@/components/ui/Badge";
import { SaveButton } from "@/components/SaveButton";

function cuisineLabel(slug: string): string {
  if (slug === "middle_eastern") return "Middle Eastern";
  if (slug === "bbq") return "BBQ";
  if (slug === "cafe") return "Cafe";
  return slug.charAt(0).toUpperCase() + slug.slice(1);
}

function formatViews(n: number): string {
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return `${n}`;
}

function formatPrice(cents: number | null, currency: string) {
  if (cents == null) return "—";
  return new Intl.NumberFormat("en-AU", {
    style: "currency",
    currency,
    maximumFractionDigits: cents % 100 === 0 ? 0 : 2,
  }).format(cents / 100);
}

export default async function PlacePage({ params }: { params: { id: string } }) {
  const place = await fetchPlace(params.id);
  if (!place) notFound();

  const me = await fetchMe();
  const savedIds = me ? new Set(await fetchSavedIds()) : new Set<string>();
  const isSaved = savedIds.has(place.id);

  return (
    <article className="pb-24">
      {/* HERO */}
      <div className="relative h-[60vh] min-h-[420px] max-h-[640px] overflow-hidden">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src={place.heroImageURL}
          alt={place.name}
          className="absolute inset-0 w-full h-full object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/10 to-black/30" />
        <div className="absolute inset-x-0 bottom-0 p-6 md:p-12 text-white">
          <div className="mx-auto max-w-7xl">
            <div className="flex items-center gap-3 text-[11px] tracking-[0.16em] uppercase opacity-80">
              {place.neighborhood}
              {place.isFeatured && (
                <Badge
                  variant={place.featuredPlan === "spotlight" ? "spotlight" : "featured"}
                >
                  {place.featuredPlan === "spotlight" ? "Spotlight" : "Featured"}
                </Badge>
              )}
            </div>
            <h1 className="display mt-3 text-5xl md:text-7xl">{place.name}</h1>
            <div className="mt-5 flex flex-wrap items-center gap-x-5 gap-y-2 text-sm md:text-base">
              <span className="flex items-center gap-1.5">
                ★ <span className="font-medium">{place.rating.toFixed(1)}</span>
              </span>
              <span>·</span>
              <span>{place.socialMentions} social mentions</span>
              <span>·</span>
              <span>{place.cuisines.map(cuisineLabel).join(", ")}</span>
              <span>·</span>
              <span>{"$".repeat(place.priceTier)}</span>
              <span className="ml-auto">
                <SaveButton placeId={place.id} initial={isSaved} />
              </span>
            </div>
          </div>
        </div>
      </div>

      <div className="mx-auto max-w-7xl px-5 md:px-8 mt-14 grid lg:grid-cols-[1fr_360px] gap-14">
        <div>
          <p className="text-xl md:text-2xl leading-relaxed text-ink-900 font-display tracking-tight max-w-2xl">
            {place.summary}
          </p>

          {place.recommendedBy.length > 0 && (
            <div className="mt-10">
              <h2 className="eyebrow mb-3">Recommended by</h2>
              <ul className="flex flex-wrap gap-2">
                {place.recommendedBy.map((h) => (
                  <li
                    key={h}
                    className="px-3 py-1.5 rounded-full bg-white border hairline text-sm"
                  >
                    {h}
                  </li>
                ))}
              </ul>
            </div>
          )}

          {/* REELS */}
          {place.reels.length > 0 && (
            <section className="mt-14">
              <div className="flex items-end justify-between">
                <h2 className="display text-3xl md:text-4xl">From creators</h2>
                <span className="text-sm text-ink-500">
                  {place.reels.length} reels
                </span>
              </div>
              <ul className="mt-6 grid grid-cols-2 md:grid-cols-4 gap-4">
                {place.reels.map((r) => (
                  <li key={r.id}>
                    <a
                      href={r.externalURL}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="block group"
                    >
                      <div className="relative aspect-[9/16] rounded-2xl overflow-hidden bg-ink-100">
                        {/* eslint-disable-next-line @next/next/no-img-element */}
                        <img
                          src={r.thumbnailURL}
                          alt={r.authorHandle}
                          className="absolute inset-0 w-full h-full object-cover group-hover:scale-[1.04] transition-transform duration-500"
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-black/70 to-transparent" />
                        <Badge
                          variant="outline"
                          className="absolute top-2 left-2 bg-cream/85 backdrop-blur border-transparent text-[10px]"
                        >
                          {r.source === "tiktok" ? "TikTok" : "Reels"}
                        </Badge>
                        <div className="absolute inset-x-0 bottom-0 p-3 text-white">
                          <div className="font-semibold text-[12px]">
                            {r.authorHandle}
                          </div>
                          <div className="text-[11px] opacity-80 flex items-center gap-3">
                            <span>▶ {formatViews(r.viewCount)}</span>
                            <span>♥ {formatViews(r.likeCount)}</span>
                          </div>
                        </div>
                      </div>
                      {r.aiSummary && (
                        <p className="mt-2 text-[12px] text-ink-500 line-clamp-3">
                          {r.aiSummary}
                        </p>
                      )}
                    </a>
                  </li>
                ))}
              </ul>
            </section>
          )}

          {/* DISHES */}
          {place.dishes.length > 0 && (
            <section className="mt-16">
              <div className="flex items-end justify-between">
                <h2 className="display text-3xl md:text-4xl">
                  What people are ordering
                </h2>
                <span className="text-sm text-ink-500">
                  {place.dishes.length} dishes
                </span>
              </div>
              <ul className="mt-6 divide-y hairline border-y hairline">
                {place.dishes.map((d) => (
                  <li key={d.id} className="py-5 flex gap-5">
                    {d.imageURL && (
                      // eslint-disable-next-line @next/next/no-img-element
                      <img
                        src={d.imageURL}
                        alt={d.name}
                        className="w-24 h-24 rounded-xl object-cover bg-ink-100 shrink-0"
                      />
                    )}
                    <div className="flex-1 min-w-0">
                      <div className="flex items-baseline justify-between gap-3">
                        <h3 className="font-semibold text-[16px]">{d.name}</h3>
                        <span className="font-semibold tabular-nums">
                          {formatPrice(d.priceCents, d.currency)}
                        </span>
                      </div>
                      <p className="text-sm text-ink-500 mt-1 line-clamp-2">
                        {d.description}
                      </p>
                      <div className="mt-2 flex items-center gap-2">
                        <StrengthBars level={d.recommendationStrength} />
                        <span className="text-[11px] uppercase font-bold tracking-[0.12em]">
                          {strengthLabel(d.recommendationStrength)}
                        </span>
                        {d.praiseQuote && (
                          <span className="text-xs text-ink-500 italic truncate">
                            · &ldquo;{d.praiseQuote}&rdquo;
                          </span>
                        )}
                      </div>
                    </div>
                  </li>
                ))}
              </ul>
            </section>
          )}
        </div>

        <aside className="lg:sticky lg:top-24 self-start">
          <div className="border hairline rounded-2xl p-6 bg-white">
            <h3 className="eyebrow mb-4">Info</h3>
            <dl className="space-y-4 text-sm">
              <Info label="Address" value={place.address} />
              <Info label="Today" value={place.openingHoursToday} />
              <Info
                label="Trend score"
                value={`${place.trendScore} / 100`}
              />
            </dl>
            <a
              href={`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(
                `${place.name} ${place.address}`,
              )}`}
              target="_blank"
              rel="noopener noreferrer"
              className="mt-6 inline-flex w-full items-center justify-center gap-2 rounded-full bg-ink-900 text-cream py-3 font-medium hover:bg-ink-700 transition-colors"
            >
              Open in maps ↗
            </a>
            {!me?.account_type && (
              <p className="text-[12px] text-ink-500 mt-3 text-center">
                <Link href="/login" className="underline">
                  Sign in
                </Link>{" "}
                to save this place.
              </p>
            )}
          </div>
        </aside>
      </div>
    </article>
  );
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <dt className="text-[11px] uppercase tracking-[0.12em] text-ink-500 mb-1">
        {label}
      </dt>
      <dd>{value}</dd>
    </div>
  );
}

function strengthLabel(level: number): string {
  if (level >= 5) return "Must order";
  if (level === 4) return "Crowd favourite";
  if (level === 3) return "Popular";
  if (level === 2) return "Mentioned";
  return "Spotted";
}

function StrengthBars({ level }: { level: number }) {
  return (
    <span className="inline-flex gap-0.5" aria-hidden>
      {[1, 2, 3, 4, 5].map((i) => (
        <span
          key={i}
          className={`w-1 h-3 rounded ${
            i <= level ? "bg-ink-900" : "bg-ink-200"
          }`}
        />
      ))}
    </span>
  );
}
