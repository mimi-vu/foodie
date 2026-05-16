import Link from "next/link";
import { redirect } from "next/navigation";
import { fetchMe, fetchMyBusiness, fetchPlace, fetchPlaces } from "@/lib/api";
import { Badge } from "@/components/ui/Badge";
import { ClaimPlace } from "./ClaimPlace";
import { SubscribeButtons } from "./SubscribeButtons";

export const dynamic = "force-dynamic";

export default async function BusinessDashboard({
  searchParams,
}: {
  searchParams: { plan?: string; status?: string };
}) {
  const me = await fetchMe();
  if (!me) redirect("/business/login");
  if (me.account_type !== "business") redirect("/account");

  const profile = await fetchMyBusiness();
  if (!profile) {
    return (
      <div className="mx-auto max-w-3xl px-5 py-20 text-center">
        <h1 className="display text-3xl">Hmm, we couldn&apos;t find your profile.</h1>
        <p className="mt-3 text-ink-500">
          Try signing in again. If this keeps happening, get in touch.
        </p>
      </div>
    );
  }

  const claimedPlace = profile.claimed_place_id
    ? await fetchPlace(profile.claimed_place_id)
    : null;
  const allPlaces = profile.claimed_place_id ? [] : await fetchPlaces();

  const planLabel =
    profile.plan === "spotlight"
      ? "Spotlight"
      : profile.plan === "featured"
        ? "Featured"
        : "Listed (free)";
  const isActive = profile.subscription_status === "active";

  return (
    <div className="mx-auto max-w-6xl px-5 md:px-8 pt-12 md:pt-16 pb-24">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <div className="eyebrow">Dashboard</div>
          <h1 className="display text-4xl md:text-5xl mt-3">
            {profile.business_name}
          </h1>
          <p className="mt-3 text-ink-500">
            Signed in as {me.email} · Plan{" "}
            <Badge
              variant={
                profile.plan === "spotlight"
                  ? "spotlight"
                  : profile.plan === "featured"
                    ? "featured"
                    : "outline"
              }
              className="ml-1 align-middle"
            >
              {planLabel}
            </Badge>
          </p>
        </div>
        <form action="/api/auth/logout" method="post">
          <button
            type="submit"
            className="text-sm text-ink-500 hover:text-ink-900 underline-offset-4 hover:underline"
          >
            Sign out
          </button>
        </form>
      </div>

      {searchParams.status === "subscribed" && (
        <div className="mt-8 rounded-2xl bg-emerald-50 border border-emerald-200 px-5 py-4 text-sm">
          You&apos;re subscribed. Your place will be featured shortly.
        </div>
      )}

      <div className="mt-12 grid lg:grid-cols-3 gap-5">
        <Stat label="Plan" value={planLabel} />
        <Stat
          label="Subscription"
          value={
            isActive
              ? "Active"
              : profile.subscription_status === "trialing"
                ? "Trialing"
                : profile.subscription_status === "past_due"
                  ? "Past due"
                  : "Inactive"
          }
        />
        <Stat
          label="Renews"
          value={
            profile.current_period_end
              ? new Date(profile.current_period_end).toLocaleDateString("en-AU", {
                  day: "numeric",
                  month: "short",
                  year: "numeric",
                })
              : "—"
          }
        />
      </div>

      <section className="mt-14">
        <h2 className="eyebrow mb-4">Your venue</h2>
        {claimedPlace ? (
          <div className="border hairline rounded-3xl overflow-hidden bg-white">
            <div className="grid md:grid-cols-[280px_1fr]">
              <div
                className="h-48 md:h-full bg-cover bg-center"
                style={{ backgroundImage: `url(${claimedPlace.heroImageURL})` }}
                aria-hidden
              />
              <div className="p-6 md:p-8">
                <div className="flex flex-wrap items-center gap-2">
                  <h3 className="display text-2xl">{claimedPlace.name}</h3>
                  {claimedPlace.isFeatured && (
                    <Badge
                      variant={
                        claimedPlace.featuredPlan === "spotlight"
                          ? "spotlight"
                          : "featured"
                      }
                    >
                      {claimedPlace.featuredPlan === "spotlight"
                        ? "Spotlight"
                        : "Featured"}
                    </Badge>
                  )}
                </div>
                <p className="text-sm text-ink-500 mt-1">
                  {claimedPlace.neighborhood} · {claimedPlace.address}
                </p>
                <p className="text-ink-700 mt-4 max-w-xl">{claimedPlace.summary}</p>
                <div className="mt-5 grid grid-cols-3 gap-4 max-w-md">
                  <Mini label="Rating" value={claimedPlace.rating.toFixed(1)} />
                  <Mini label="Mentions" value={`${claimedPlace.socialMentions}`} />
                  <Mini label="Trend" value={`${claimedPlace.trendScore}`} />
                </div>
                <div className="mt-6 flex items-center gap-3">
                  <Link
                    href={`/place/${claimedPlace.id}`}
                    className="text-sm text-ink-900 underline underline-offset-4"
                  >
                    See public page →
                  </Link>
                </div>
              </div>
            </div>
          </div>
        ) : (
          <ClaimPlace places={allPlaces} />
        )}
      </section>

      <section className="mt-14">
        <h2 className="eyebrow mb-4">Plan & billing</h2>
        <div className="border hairline rounded-3xl p-6 md:p-8 bg-white">
          {profile.claimed_place_id ? (
            <SubscribeButtons
              currentPlan={profile.plan}
              status={profile.subscription_status}
              suggestedPlan={searchParams.plan}
            />
          ) : (
            <p className="text-ink-500">
              Claim a venue first, then choose a subscription tier to be featured.
            </p>
          )}
        </div>
      </section>
    </div>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div className="border hairline rounded-2xl p-5 bg-white">
      <div className="eyebrow mb-2">{label}</div>
      <div className="display text-2xl">{value}</div>
    </div>
  );
}

function Mini({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <div className="text-[10px] uppercase tracking-[0.14em] text-ink-500">
        {label}
      </div>
      <div className="font-display text-xl mt-0.5">{value}</div>
    </div>
  );
}
