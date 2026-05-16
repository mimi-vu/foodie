import Link from "next/link";
import { ButtonLink } from "@/components/ui/Button";
import { Badge } from "@/components/ui/Badge";

export const metadata = {
  title: "Foodie for Restaurants — Get featured on the city's most engaged food map.",
  description:
    "Claim your spot on Foodie. Get featured in the carousels diners actually scroll. Plans from free to spotlight, monthly.",
};

const PLANS = [
  {
    name: "Listed",
    tagline: "Be on the map.",
    price: "Free",
    cadence: "forever",
    features: [
      "Claim your venue",
      "Edit hours, address & menu",
      "Reply to creator mentions",
      "Basic analytics",
    ],
    cta: "Claim free",
    href: "/business/signup",
    variant: "outline" as const,
    plan: "listed",
  },
  {
    name: "Featured",
    tagline: "Cut to the front of the carousel.",
    price: "$49",
    cadence: "/month",
    badge: "Most popular",
    features: [
      "Everything in Listed",
      "Featured badge on your card",
      "Boosted rank in trending",
      "Add a hero reel of your choosing",
      "Weekly performance digest",
    ],
    cta: "Start 14-day trial",
    href: "/business/signup?plan=featured",
    variant: "primary" as const,
    plan: "featured",
  },
  {
    name: "Spotlight",
    tagline: "Own the moment.",
    price: "$129",
    cadence: "/month",
    features: [
      "Everything in Featured",
      "Spotlight on home for one week / month",
      "Priority support",
      "Custom photography credit",
      "Quarterly trend report for your category",
    ],
    cta: "Talk to us",
    href: "/business/signup?plan=spotlight",
    variant: "accent" as const,
    plan: "spotlight",
  },
];

export default function BusinessLanding() {
  return (
    <>
      <section className="bg-cream">
        <div className="mx-auto max-w-7xl px-5 md:px-8 pt-20 md:pt-28 pb-16">
          <div className="eyebrow">For restaurants & cafes</div>
          <h1 className="display mt-6 text-[44px] md:text-[88px] leading-[0.98] max-w-4xl">
            Show up where diners are <em className="not-italic text-accent">already searching</em>.
          </h1>
          <p className="mt-7 text-lg md:text-xl text-ink-700 max-w-2xl leading-relaxed">
            Foodie maps the cafés and restaurants going viral on TikTok, Reels and
            Shorts. Claim your spot, share what people should order, and get
            featured to the diners closest to you.
          </p>
          <div className="mt-9 flex flex-wrap gap-3">
            <ButtonLink href="/business/signup" size="lg">
              Get started — free
            </ButtonLink>
            <ButtonLink href="#pricing" variant="outline" size="lg">
              See pricing
            </ButtonLink>
          </div>
          <div className="mt-12 grid sm:grid-cols-3 gap-6 max-w-4xl">
            <Stat value="3.2×" label="More saves on featured cards vs unclaimed listings" />
            <Stat value="< 24h" label="Average time to first save after going featured" />
            <Stat value="48k+" label="Reels indexed monthly across our cities" />
          </div>
        </div>
      </section>

      <section className="border-y hairline bg-white">
        <div className="mx-auto max-w-7xl px-5 md:px-8 py-20">
          <div className="grid md:grid-cols-3 gap-10">
            <Step
              n="01"
              title="Claim your place"
              body="Find your venue on Foodie and claim it in 60 seconds. We verify ownership before any edits go live."
            />
            <Step
              n="02"
              title="Tell your story"
              body="Update your menu, set your signature dish, and pin the reel you'd actually want a stranger to watch."
            />
            <Step
              n="03"
              title="Choose visibility"
              body="Stay listed for free, or boost into Featured / Spotlight for guaranteed placement in the carousels diners scroll."
            />
          </div>
        </div>
      </section>

      <section id="pricing" className="bg-cream">
        <div className="mx-auto max-w-7xl px-5 md:px-8 py-24">
          <div className="text-center max-w-2xl mx-auto">
            <div className="eyebrow">Pricing</div>
            <h2 className="display text-4xl md:text-5xl mt-4">
              Simple, monthly, cancel anytime.
            </h2>
            <p className="mt-4 text-ink-500">
              All plans include claiming, editing, and replying to creator
              mentions. Featured & Spotlight add reach.
            </p>
          </div>

          <div className="mt-14 grid md:grid-cols-3 gap-5">
            {PLANS.map((p) => (
              <div
                key={p.name}
                className={`rounded-3xl p-7 md:p-8 flex flex-col ${
                  p.plan === "featured"
                    ? "bg-ink-900 text-cream"
                    : "bg-white border hairline"
                }`}
              >
                <div className="flex items-center justify-between">
                  <div className="font-display text-2xl">{p.name}</div>
                  {p.badge && (
                    <Badge variant={p.plan === "featured" ? "spotlight" : "featured"}>
                      {p.badge}
                    </Badge>
                  )}
                </div>
                <p
                  className={`mt-2 text-sm ${
                    p.plan === "featured" ? "text-cream/70" : "text-ink-500"
                  }`}
                >
                  {p.tagline}
                </p>
                <div className="mt-6 flex items-baseline gap-1">
                  <div className="display text-5xl">{p.price}</div>
                  <div
                    className={`text-sm ${
                      p.plan === "featured" ? "text-cream/60" : "text-ink-500"
                    }`}
                  >
                    {p.cadence}
                  </div>
                </div>
                <ul
                  className={`mt-7 space-y-3 text-sm flex-1 ${
                    p.plan === "featured" ? "text-cream/85" : "text-ink-700"
                  }`}
                >
                  {p.features.map((f) => (
                    <li key={f} className="flex gap-2">
                      <span aria-hidden>✓</span>
                      <span>{f}</span>
                    </li>
                  ))}
                </ul>
                <div className="mt-8">
                  <ButtonLink
                    href={p.href}
                    variant={p.variant}
                    size="lg"
                    className="w-full justify-center"
                  >
                    {p.cta}
                  </ButtonLink>
                </div>
              </div>
            ))}
          </div>

          <p className="mt-10 text-center text-sm text-ink-500 max-w-xl mx-auto">
            Subscriptions are billed monthly via Stripe. We never charge for
            claiming a venue — that&apos;s yours, free, forever.
          </p>
        </div>
      </section>

      <section className="bg-white">
        <div className="mx-auto max-w-7xl px-5 md:px-8 py-24">
          <h2 className="display text-3xl md:text-4xl max-w-2xl">
            Questions diners <em className="not-italic text-accent">don&apos;t</em> ask but
            you might.
          </h2>
          <dl className="mt-10 grid md:grid-cols-2 gap-x-12 gap-y-8 max-w-5xl">
            {FAQ.map((q) => (
              <div key={q.q}>
                <dt className="font-semibold text-[16px]">{q.q}</dt>
                <dd className="mt-2 text-ink-500 leading-relaxed">{q.a}</dd>
              </div>
            ))}
          </dl>
          <div className="mt-14 flex items-center gap-3">
            <ButtonLink href="/business/signup" size="lg">
              Claim your place
            </ButtonLink>
            <Link
              href="/business/login"
              className="text-sm text-ink-500 underline-offset-4 hover:underline"
            >
              Already have a business account? Sign in
            </Link>
          </div>
        </div>
      </section>
    </>
  );
}

function Step({ n, title, body }: { n: string; title: string; body: string }) {
  return (
    <div>
      <div className="text-accent font-display text-3xl">{n}</div>
      <h3 className="display text-2xl mt-4">{title}</h3>
      <p className="mt-3 text-ink-500 leading-relaxed">{body}</p>
    </div>
  );
}

function Stat({ value, label }: { value: string; label: string }) {
  return (
    <div>
      <div className="display text-4xl md:text-5xl">{value}</div>
      <div className="mt-2 text-sm text-ink-500 max-w-[24ch] leading-relaxed">{label}</div>
    </div>
  );
}

const FAQ = [
  {
    q: "How do you verify I actually own the restaurant?",
    a: "We send a one-time code to your venue's public phone number or email — same as Google Business. Takes about 2 minutes.",
  },
  {
    q: "What happens if I don't subscribe?",
    a: "Nothing bad. You stay on the map, you can edit your details, and you keep replying to mentions — for free, forever.",
  },
  {
    q: "Can I cancel anytime?",
    a: "Yes, from the Billing page. You'll keep your benefits until the end of the current period.",
  },
  {
    q: "Do you take a cut of bookings?",
    a: "No. Foodie isn't a booking platform — diners go straight to your channels. Your subscription is the entire relationship.",
  },
];
