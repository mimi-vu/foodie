import Link from "next/link";
import { LoginForm } from "./LoginForm";

export const dynamic = "force-dynamic";

export default function LoginPage({
  searchParams,
}: {
  searchParams: { next?: string; message?: string };
}) {
  return (
    <div className="min-h-[80vh] grid lg:grid-cols-2">
      <div className="hidden lg:block relative bg-ink-900">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src="https://images.unsplash.com/photo-1559925393-8be0ec4767c8?auto=format&fit=crop&w=1400&q=80"
          alt=""
          className="absolute inset-0 w-full h-full object-cover opacity-80"
        />
        <div className="absolute inset-0 bg-gradient-to-tr from-black/70 via-black/30 to-transparent" />
        <div className="relative h-full flex flex-col justify-end p-12 text-cream">
          <div className="eyebrow text-cream/60">Foodie</div>
          <h2 className="display text-5xl mt-4 leading-[1.05] max-w-md">
            Save the spots you love. Open them on any device.
          </h2>
          <p className="mt-5 text-cream/80 max-w-md">
            Your saved restaurants sync between the iOS app and the web —
            so the next time a friend asks &ldquo;where should we go?&rdquo;,
            you have an answer.
          </p>
        </div>
      </div>
      <div className="flex items-center justify-center px-6 py-16">
        <div className="w-full max-w-md">
          <Link href="/" className="font-display text-2xl">
            Foodie
          </Link>
          <h1 className="display text-4xl mt-10">Welcome back.</h1>
          <p className="mt-3 text-ink-500">
            Sign in to access your saved restaurants.
          </p>
          {searchParams.message && (
            <div className="mt-6 rounded-xl bg-ink-100 px-4 py-3 text-sm">
              {searchParams.message}
            </div>
          )}
          <LoginForm next={searchParams.next} />
          <p className="mt-8 text-sm text-ink-500">
            New here?{" "}
            <Link
              href={`/signup${
                searchParams.next
                  ? `?next=${encodeURIComponent(searchParams.next)}`
                  : ""
              }`}
              className="text-ink-900 underline"
            >
              Create an account
            </Link>
          </p>
          <p className="mt-2 text-sm text-ink-500">
            Restaurant owner?{" "}
            <Link href="/business/login" className="text-ink-900 underline">
              Business sign in
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
