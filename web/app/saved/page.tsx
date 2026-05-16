import Link from "next/link";
import { redirect } from "next/navigation";
import { fetchMe, fetchSaved } from "@/lib/api";
import { PlaceCard } from "@/components/PlaceCard";

export const dynamic = "force-dynamic";

export default async function SavedPage() {
  const me = await fetchMe();
  if (!me) {
    redirect("/login?next=/saved");
  }
  const saved = await fetchSaved();

  return (
    <div className="mx-auto max-w-7xl px-5 md:px-8 pt-12 md:pt-16 pb-24">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <div className="eyebrow">Your library</div>
          <h1 className="display text-4xl md:text-5xl mt-3">Saved restaurants</h1>
          <p className="mt-3 text-ink-500 max-w-md">
            {saved.length === 0
              ? "Tap the heart on any restaurant to save it for later. They show up here and on the iOS app."
              : `${saved.length} restaurant${saved.length === 1 ? "" : "s"} ready when you are.`}
          </p>
        </div>
        <Link
          href="/"
          className="text-sm text-ink-500 hover:text-ink-900 underline-offset-4 hover:underline"
        >
          ← Discover more
        </Link>
      </div>

      {saved.length === 0 ? (
        <div className="mt-16 border hairline rounded-3xl py-20 text-center">
          <div className="text-6xl">♡</div>
          <h2 className="display text-2xl mt-4">Nothing saved yet</h2>
          <p className="text-ink-500 mt-2 max-w-sm mx-auto">
            Browse the map, find a place that catches your eye, and tap the
            heart to keep it.
          </p>
          <Link
            href="/search"
            className="inline-block mt-6 px-5 py-3 bg-ink-900 text-cream rounded-full text-sm font-medium hover:bg-ink-700 transition-colors"
          >
            Start browsing
          </Link>
        </div>
      ) : (
        <ul className="mt-10 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-5">
          {saved.map((p) => (
            <li key={p.id}>
              <PlaceCard place={p} initialSaved={true} />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
