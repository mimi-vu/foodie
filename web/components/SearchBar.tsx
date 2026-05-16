"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";

export function SearchBar({ defaultValue = "" }: { defaultValue?: string }) {
  const router = useRouter();
  const [q, setQ] = useState(defaultValue);

  function submit(e: React.FormEvent) {
    e.preventDefault();
    const v = q.trim();
    router.push(v ? `/search?q=${encodeURIComponent(v)}` : "/search");
  }

  return (
    <form
      onSubmit={submit}
      className="group flex items-center gap-2 bg-white border hairline rounded-full pl-5 pr-2 py-2 shadow-[0_4px_24px_-12px_rgba(0,0,0,0.18)] focus-within:ring-2 focus-within:ring-ink-900"
    >
      <svg
        viewBox="0 0 24 24"
        width="18"
        height="18"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
        className="text-ink-500"
        aria-hidden
      >
        <circle cx="11" cy="11" r="7" />
        <path d="m21 21-4.3-4.3" />
      </svg>
      <input
        type="search"
        name="q"
        value={q}
        onChange={(e) => setQ(e.target.value)}
        placeholder="Search restaurants, dishes, neighborhoods…"
        className="flex-1 py-2 bg-transparent outline-none text-[15px] placeholder:text-ink-300"
        autoComplete="off"
      />
      <button
        type="submit"
        className="bg-ink-900 text-cream rounded-full px-5 py-2.5 text-sm font-medium hover:bg-ink-700 transition-colors"
      >
        Search
      </button>
    </form>
  );
}
