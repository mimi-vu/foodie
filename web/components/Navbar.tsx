import Link from "next/link";
import type { User } from "@/lib/types";

export function Navbar({ user }: { user: User | null }) {
  return (
    <header className="sticky top-0 z-40 backdrop-blur bg-cream/85 border-b hairline">
      <div className="mx-auto max-w-7xl px-5 md:px-8 py-4 flex items-center gap-8">
        <Link
          href="/"
          className="display text-[26px] leading-none lowercase select-none"
          aria-label="Foodie home"
        >
          foodie<span className="text-accent">.</span>
        </Link>

        <nav className="hidden md:flex items-center gap-7 text-sm text-ink-700">
          <Link href="/" className="hover:text-ink-900 transition-colors">
            Discover
          </Link>
          <Link href="/search" className="hover:text-ink-900 transition-colors">
            Search
          </Link>
          <Link href="/business" className="hover:text-ink-900 transition-colors">
            For restaurants
          </Link>
        </nav>

        <div className="ml-auto flex items-center gap-3 text-sm">
          {user ? (
            <>
              <Link
                href="/saved"
                className="hidden sm:inline text-ink-700 hover:text-ink-900"
              >
                Saved
              </Link>
              <Link
                href={user.account_type === "business" ? "/business/dashboard" : "/account"}
                className="font-medium"
              >
                {user.display_name.split(" ")[0]}
              </Link>
              <form action="/api/auth/logout" method="post">
                <button
                  type="submit"
                  className="text-ink-500 hover:text-ink-900 transition-colors"
                >
                  Sign out
                </button>
              </form>
            </>
          ) : (
            <>
              <Link
                href="/login"
                className="text-ink-700 hover:text-ink-900 transition-colors"
              >
                Sign in
              </Link>
              <Link
                href="/signup"
                className="inline-flex items-center gap-1.5 bg-ink-900 text-cream rounded-full px-4 py-2 font-medium hover:bg-ink-700 transition-colors"
              >
                Join free
              </Link>
            </>
          )}
        </div>
      </div>
    </header>
  );
}
