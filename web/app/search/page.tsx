import Link from "next/link";
import { fetchPlaces, fetchMe, fetchSavedIds } from "@/lib/api";
import { PlaceCard } from "@/components/PlaceCard";
import { SearchBar } from "@/components/SearchBar";

export const dynamic = "force-dynamic";

const EXTERNAL_PROVIDERS = [
  {
    name: "TikTok",
    subtitle: "Search videos and creators",
    url: (q: string) => `https://www.tiktok.com/search?q=${encodeURIComponent(q)}`,
    accent: "bg-ink-900 text-white",
  },
  {
    name: "Instagram Reels",
    subtitle: "Search Reels and tagged posts",
    url: (q: string) =>
      `https://www.instagram.com/explore/search/keyword/?q=${encodeURIComponent(q)}`,
    accent: "bg-[#c7204b] text-white",
  },
  {
    name: "YouTube Shorts",
    subtitle: "Search Shorts and reviews",
    url: (q: string) =>
      `https://www.youtube.com/results?search_query=${encodeURIComponent(
        q,
      )}&sp=EgIYAQ%253D%253D`,
    accent: "bg-[#cf1a1f] text-white",
  },
  {
    name: "Google",
    subtitle: "Search the open web",
    url: (q: string) => `https://www.google.com/search?q=${encodeURIComponent(q)}`,
    accent: "bg-[#226feb] text-white",
  },
];

export default async function SearchPage({
  searchParams,
}: {
  searchParams: { q?: string };
}) {
  const q = (searchParams.q ?? "").trim();
  const me = await fetchMe();
  const savedIds = me ? new Set(await fetchSavedIds()) : new Set<string>();
  const places = await fetchPlaces({ q });

  return (
    <div className="mx-auto max-w-7xl px-5 md:px-8 pt-10 md:pt-14 pb-24">
      <h1 className="display text-4xl md:text-5xl">
        {q ? <>Results for &ldquo;{q}&rdquo;</> : <>Search</>}
      </h1>
      <div className="mt-6 max-w-2xl">
        <SearchBar defaultValue={q} />
      </div>

      {q && (
        <>
          <SectionHead title={`On Foodie · ${places.length}`} />
          {places.length === 0 ? (
            <p className="text-ink-500 mt-2 max-w-md">
              No matches yet. Try one of the platforms below — the next time
              someone in your city posts about &ldquo;{q}&rdquo;, it&apos;ll show up here.
            </p>
          ) : (
            <ul className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-5">
              {places.map((p) => (
                <li key={p.id}>
                  <PlaceCard place={p} initialSaved={savedIds.has(p.id)} />
                </li>
              ))}
            </ul>
          )}

          <SectionHead title="Search elsewhere" />
          <ul className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {EXTERNAL_PROVIDERS.map((p) => (
              <li key={p.name}>
                <a
                  href={p.url(q)}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="block group border hairline rounded-2xl p-5 hover:border-ink-900 transition-colors bg-white"
                >
                  <div
                    className={`w-11 h-11 ${p.accent} rounded-xl flex items-center justify-center font-bold text-sm`}
                  >
                    {p.name[0]}
                  </div>
                  <div className="mt-4 font-semibold text-[15px]">
                    Search &ldquo;{q}&rdquo; on {p.name}
                  </div>
                  <div className="mt-1 text-[12px] text-ink-500">
                    {p.subtitle}
                  </div>
                  <div className="mt-3 text-xs text-ink-500 group-hover:text-accent transition-colors">
                    Open ↗
                  </div>
                </a>
              </li>
            ))}
          </ul>
        </>
      )}

      {!q && (
        <div className="mt-10">
          <SectionHead title="Popular searches" />
          <ul className="flex flex-wrap gap-2">
            {[
              "pizza",
              "ramen",
              "brunch",
              "khao soi",
              "oysters",
              "pho",
              "natural wine",
              "tacos",
              "soft serve",
            ].map((s) => (
              <li key={s}>
                <Link
                  href={`/search?q=${encodeURIComponent(s)}`}
                  className="px-4 py-2.5 rounded-full bg-white border hairline hover:border-ink-900 transition-colors text-sm"
                >
                  {s}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}

function SectionHead({ title }: { title: string }) {
  return (
    <h2 className="eyebrow mt-12 mb-5 first:mt-10">{title}</h2>
  );
}
