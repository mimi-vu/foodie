"use client";

import { useState, useMemo } from "react";
import { useRouter } from "next/navigation";
import type { Place } from "@/lib/types";
import { Input } from "@/components/ui/Input";
import { Button } from "@/components/ui/Button";

export function ClaimPlace({ places }: { places: Place[] }) {
  const router = useRouter();
  const [q, setQ] = useState("");
  const [pickedId, setPickedId] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const matches = useMemo(() => {
    if (!q.trim()) return places.slice(0, 8);
    const needle = q.toLowerCase();
    return places
      .filter(
        (p) =>
          p.name.toLowerCase().includes(needle) ||
          p.neighborhood.toLowerCase().includes(needle) ||
          p.address.toLowerCase().includes(needle),
      )
      .slice(0, 12);
  }, [q, places]);

  async function claim() {
    if (!pickedId) return;
    setBusy(true);
    setError(null);
    try {
      const res = await fetch("/api/business/claim", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ place_id: pickedId }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) {
        setError(body?.error ?? "Could not claim that place.");
      } else {
        router.refresh();
      }
    } catch {
      setError("Network error. Try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="border hairline rounded-3xl p-6 md:p-8 bg-white">
      <h3 className="display text-2xl">Claim your venue</h3>
      <p className="text-ink-500 mt-2 max-w-xl">
        Search for your restaurant in our directory. Once you claim it,
        you&apos;ll be able to edit details and (optionally) subscribe to be
        featured.
      </p>
      <div className="mt-5 max-w-md">
        <Input
          label="Search by name, suburb, or address"
          value={q}
          onChange={(e) => setQ(e.target.value)}
          placeholder="e.g. Potts Point, Inari, Crown St…"
        />
      </div>

      <ul className="mt-6 grid sm:grid-cols-2 gap-3 max-h-[440px] overflow-auto pr-1">
        {matches.map((p) => {
          const picked = pickedId === p.id;
          return (
            <li key={p.id}>
              <button
                type="button"
                onClick={() => setPickedId(picked ? null : p.id)}
                className={`w-full text-left flex gap-3 p-3 rounded-2xl border transition-colors ${
                  picked
                    ? "border-ink-900 bg-ink-100"
                    : "hairline hover:border-ink-900"
                }`}
                aria-pressed={picked}
              >
                <div
                  className="w-16 h-16 rounded-xl bg-cover bg-center shrink-0"
                  style={{ backgroundImage: `url(${p.heroImageURL})` }}
                  aria-hidden
                />
                <div className="min-w-0">
                  <div className="font-semibold truncate">{p.name}</div>
                  <div className="text-xs text-ink-500 truncate">
                    {p.neighborhood} · {p.address}
                  </div>
                  <div className="text-xs text-ink-500 mt-1">
                    {p.cuisines.slice(0, 3).join(" · ")}
                  </div>
                </div>
              </button>
            </li>
          );
        })}
        {matches.length === 0 && (
          <li className="text-sm text-ink-500 col-span-full">
            No matches. We index new venues weekly — drop us a note if yours is
            missing.
          </li>
        )}
      </ul>

      {error && <div className="mt-4 text-sm text-accent">{error}</div>}

      <div className="mt-6 flex items-center gap-3">
        <Button onClick={claim} disabled={!pickedId || busy} size="lg">
          {busy ? "Claiming…" : "Claim selected venue"}
        </Button>
        {pickedId && (
          <button
            type="button"
            className="text-sm text-ink-500 hover:underline"
            onClick={() => setPickedId(null)}
          >
            Clear
          </button>
        )}
      </div>
    </div>
  );
}
