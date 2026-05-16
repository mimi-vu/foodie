import type { Place } from "@/lib/types";
import { PlaceCard } from "./PlaceCard";

export function PlaceCarousel({
  title,
  subtitle,
  places,
  savedIds,
}: {
  title: string;
  subtitle?: string;
  places: Place[];
  savedIds: Set<string>;
}) {
  if (places.length === 0) return null;
  return (
    <section className="mt-16">
      <div className="mx-auto max-w-7xl px-5 md:px-8 flex items-end justify-between gap-6">
        <div>
          <h2 className="display text-3xl md:text-4xl">{title}</h2>
          {subtitle ? (
            <p className="mt-1.5 text-ink-500 text-sm md:text-base">{subtitle}</p>
          ) : null}
        </div>
        <span className="text-xs text-ink-500 hidden sm:inline">
          ← swipe to browse
        </span>
      </div>

      <div className="mt-6 scroll-mask-r">
        <ul className="flex gap-5 overflow-x-auto snap-x snap-mandatory px-5 md:px-8 pb-5">
          {places.map((p) => (
            <li
              key={p.id}
              className="snap-start shrink-0 w-[78vw] sm:w-[44vw] md:w-[32vw] lg:w-[280px]"
            >
              <PlaceCard
                place={p}
                initialSaved={savedIds.has(p.id)}
                size="md"
              />
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
