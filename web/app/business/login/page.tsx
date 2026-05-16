import Link from "next/link";
import { LoginForm } from "../../login/LoginForm";

export const dynamic = "force-dynamic";

export default function BusinessLoginPage({
  searchParams,
}: {
  searchParams: { next?: string };
}) {
  return (
    <div className="mx-auto max-w-md px-5 py-20">
      <Link href="/business" className="font-display text-2xl">
        Foodie<span className="text-accent">.</span>
        <span className="ml-1 text-sm align-top text-ink-500">for restaurants</span>
      </Link>
      <h1 className="display text-4xl mt-10">Business sign in.</h1>
      <p className="mt-3 text-ink-500">
        Manage your venue, edit your story, and track how diners find you.
      </p>
      <LoginForm next={searchParams.next || "/business/dashboard"} />
      <p className="mt-8 text-sm text-ink-500">
        Don&apos;t have a business account yet?{" "}
        <Link href="/business/signup" className="text-ink-900 underline">
          Create one
        </Link>
      </p>
    </div>
  );
}
