import Link from "next/link";
import { SignupForm } from "./SignupForm";

export const dynamic = "force-dynamic";

export default function SignupPage({
  searchParams,
}: {
  searchParams: { next?: string };
}) {
  return (
    <div className="mx-auto max-w-md px-5 py-20">
      <Link href="/" className="font-display text-2xl">
        Foodie
      </Link>
      <h1 className="display text-4xl mt-10">Create your account.</h1>
      <p className="mt-3 text-ink-500">
        Save restaurants, sync with the iOS app, and follow the spots
        going viral in your city.
      </p>
      <SignupForm next={searchParams.next} />
      <p className="mt-8 text-sm text-ink-500">
        Already have an account?{" "}
        <Link
          href={`/login${
            searchParams.next ? `?next=${encodeURIComponent(searchParams.next)}` : ""
          }`}
          className="text-ink-900 underline"
        >
          Sign in
        </Link>
      </p>
      <p className="mt-2 text-sm text-ink-500">
        Restaurant owner?{" "}
        <Link href="/business/signup" className="text-ink-900 underline">
          Create a business account
        </Link>
      </p>
    </div>
  );
}
