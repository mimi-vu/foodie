import Link from "next/link";
import { BusinessSignupForm } from "./BusinessSignupForm";

export const dynamic = "force-dynamic";

export default function BusinessSignupPage({
  searchParams,
}: {
  searchParams: { plan?: string };
}) {
  const plan =
    searchParams.plan === "spotlight"
      ? "spotlight"
      : searchParams.plan === "featured"
        ? "featured"
        : "listed";

  return (
    <div className="min-h-[80vh] grid lg:grid-cols-2">
      <div className="hidden lg:block bg-ink-900 text-cream relative overflow-hidden">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src="https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=1400&q=80"
          alt=""
          className="absolute inset-0 w-full h-full object-cover opacity-50"
        />
        <div className="absolute inset-0 bg-gradient-to-tr from-black/80 via-black/40 to-transparent" />
        <div className="relative h-full flex flex-col justify-end p-12">
          <div className="eyebrow text-cream/60">For restaurants</div>
          <h2 className="display text-5xl mt-4 leading-[1.05] max-w-md">
            Get listed in 60 seconds.
          </h2>
          <p className="mt-5 text-cream/80 max-w-md">
            Claiming is free, forever. Subscribe whenever you&apos;re ready
            to be featured in the carousels diners actually scroll.
          </p>
        </div>
      </div>
      <div className="flex items-center justify-center px-6 py-16">
        <div className="w-full max-w-md">
          <Link href="/business" className="font-display text-2xl">
            Foodie<span className="text-accent">.</span>
            <span className="ml-1 text-sm align-top text-ink-500">for restaurants</span>
          </Link>
          <h1 className="display text-4xl mt-10">Create a business account.</h1>
          <p className="mt-3 text-ink-500">
            We&apos;ll create your business profile.{" "}
            {plan !== "listed" && (
              <>
                You picked{" "}
                <span className="font-medium text-ink-900">
                  {plan[0].toUpperCase() + plan.slice(1)}
                </span>{" "}
                — finish onboarding and head to billing to subscribe.
              </>
            )}
          </p>
          <BusinessSignupForm intendedPlan={plan} />
          <p className="mt-8 text-sm text-ink-500">
            Already have an account?{" "}
            <Link href="/business/login" className="text-ink-900 underline">
              Sign in
            </Link>
          </p>
          <p className="mt-2 text-sm text-ink-500">
            Just looking for a restaurant?{" "}
            <Link href="/" className="text-ink-900 underline">
              Browse Foodie
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
