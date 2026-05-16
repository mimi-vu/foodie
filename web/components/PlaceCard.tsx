import Link from "next/link";
import Image from "next/image";
import type { Place } from "@/lib/types";
import { Badge } from "@/components/ui/Badge";
import { SaveButton } from "@/components/SaveButton";

function trendLabel(score: number): string | null {
  if (score >= 90) return "Viral this week";
  if (score >= 75) return "Trending";
  if (score >= 60) return "Hot pick";
  return null;
}

function cuisineLabel(slug: string): string {
  if (slug === "middle_eastern") return "Middle Eastern";
  if (slug === "bbq") return "BBQ";
  if (slug === "cafe") return "Cafe";
  return slug.charAt(0).toUpperCase() + slug.slice(1);
}

export function PlaceCard({
  place,
  initialSaved = false,
  size = "md",
}: {
  place: Place;
  initialSaved?: boolean;
  size?: "sm" | "md" | "lg";
}) {
  const imageH =
    size === "lg" ? "h-72" : size === "sm" ? "h-44" : "h-56";
  const badge = trendLabel(place.trendScore);

  return (
    <article className="group flex flex-col gap-3">
      <Link
        href={`/place/${place.id}`}
        className={`relative ${imageH} block overflow-hidden rounded-2xl bg-ink-100`}
      >
        <Image
          src={place.heroImageURL}
          alt={place.name}
          fill
          className="object-cover transition-transform duration-500 group-hover:scale-[1.03]"
          sizes="(min-width: 1024px) 33vw, (min-width: 640px) 50vw, 90vw"
        />
        <div className="absolute inset-x-0 top-0 p-3 flex items-start justify-between">
          {place.isFeatured ? (
            <Badge variant={place.featuredPlan === "spotlight" ? "spotlight" : "featured"}>
              {place.featuredPlan === "spotlight" ? "Spotlight" : "Featured"}
            </Badge>
          ) : badge ? (
            <Badge variant="outline" className="bg-cream/85 backdrop-blur border-transparent">
              {badge}
            </Badge>
          ) : (
            <span />
          )}
          <SaveButton placeId={place.id} initial={initialSaved} />
        </div>
      </Link>

      <div className="px-0.5">
        <div className="flex items-baseline justify-between gap-3">
          <h3 className="font-semibold text-[15px] truncate">{place.name}</h3>
          <div className="flex items-center gap-1 text-[13px]">
            <span aria-hidden>★</span>
            <span className="font-medium">{place.rating.toFixed(1)}</span>
          </div>
        </div>
        <p className="mt-0.5 text-[13px] text-ink-500 truncate">
          {place.neighborhood} · {place.cuisines.map(cuisineLabel).join(", ")}
        </p>
        <p className="mt-1.5 text-[12px] text-ink-500 flex items-center gap-2">
          <span>▶ {place.reels.length} reels</span>
          <span aria-hidden>·</span>
          <span>{place.socialMentions} mentions</span>
          <span className="ml-auto text-ink-900 font-semibold">
            {"$".repeat(place.priceTier)}
          </span>
        </p>
      </div>
    </article>
  );
}
