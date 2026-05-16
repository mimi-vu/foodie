"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Button } from "@/components/ui/Button";

const TIERS = [
  {
    plan: "featured" as const,
    name: "Featured",
    price: "$49 / month",
    blurb: "Boosted into the trending carousels.",
  },
  {
    plan: "spotlight" as const,
    name: "Spotlight",
    price: "$129 / month",
    blurb: "Featured + a week on home each month.",
  },
];

export function SubscribeButtons({
  currentPlan,
  status,
  suggestedPlan,
}: {
  currentPlan: string;
  status: string;
  suggestedPlan?: string;
}) {
  const router = useRouter();
  const [busy, setBusy] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [info, setInfo] = useState<string | null>(null);

  async function subscribe(plan: "featured" | "spotlight") {
    setBusy(plan);
    setError(null);
    setInfo(null);
    try {
      const res = await fetch("/api/business/subscribe", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ plan }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) {
        setError(body?.error ?? "Could not start checkout.");
      } else if (body?.url && !body?.is_mock) {
        window.location.href = body.url;
      } else {
        setInfo("Subscription activated (demo mode — no real Stripe charge).");
        router.refresh();
      }
    } catch {
      setError("Network error. Try again.");
    } finally {
      setBusy(null);
    }
  }

  async function openPortal() {
    setBusy("portal");
    setError(null);
    setInfo(null);
    try {
      const res = await fetch("/api/business/portal", { method: "POST" });
      const body = await res.json().catch(() => null);
      if (!res.ok) {
        setError(body?.error ?? "Could not open billing portal.");
      } else if (body?.url && !body?.is_mock) {
        window.location.href = body.url;
      } else {
        setInfo("Billing portal is mocked in demo mode.");
      }
    } catch {
      setError("Network error.");
    } finally {
      setBusy(null);
    }
  }

  const isActive = status === "active";

  return (
    <div>
      <div className="flex flex-wrap items-baseline justify-between gap-3">
        <div>
          <h3 className="display text-2xl">
            {isActive ? "You're subscribed." : "Choose a plan."}
          </h3>
          <p className="text-ink-500 mt-1">
            {isActive
              ? `Currently on ${currentPlan[0].toUpperCase() + currentPlan.slice(1)}. You can switch any time.`
              : "Cancel any time, billed monthly via Stripe."}
          </p>
        </div>
        {isActive && (
          <Button
            onClick={openPortal}
            variant="outline"
            disabled={busy === "portal"}
          >
            {busy === "portal" ? "Opening…" : "Manage billing"}
          </Button>
        )}
      </div>
      <div className="mt-6 grid md:grid-cols-2 gap-4">
        {TIERS.map((t) => {
          const isCurrent = currentPlan === t.plan && isActive;
          const highlighted = !isActive && suggestedPlan === t.plan;
          return (
            <div
              key={t.plan}
              className={`rounded-2xl p-5 border ${
                highlighted
                  ? "border-ink-900 bg-ink-100"
                  : isCurrent
                    ? "border-ink-900 bg-white"
                    : "hairline bg-white"
              }`}
            >
              <div className="flex items-baseline justify-between gap-3">
                <div className="font-display text-xl">{t.name}</div>
                <div className="text-sm text-ink-500">{t.price}</div>
              </div>
              <p className="text-sm text-ink-500 mt-1">{t.blurb}</p>
              <div className="mt-4">
                <Button
                  onClick={() => subscribe(t.plan)}
                  disabled={busy !== null || isCurrent}
                  variant={highlighted || isCurrent ? "primary" : "outline"}
                  className="w-full justify-center"
                >
                  {isCurrent
                    ? "Current plan"
                    : busy === t.plan
                      ? "Starting…"
                      : `Choose ${t.name}`}
                </Button>
              </div>
            </div>
          );
        })}
      </div>
      {error && <div className="mt-4 text-sm text-accent">{error}</div>}
      {info && <div className="mt-4 text-sm text-ink-500">{info}</div>}
    </div>
  );
}
