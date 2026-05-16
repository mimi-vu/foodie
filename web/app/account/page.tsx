import Link from "next/link";
import { redirect } from "next/navigation";
import { fetchMe, fetchSavedIds } from "@/lib/api";

export const dynamic = "force-dynamic";

export default async function AccountPage() {
  const me = await fetchMe();
  if (!me) redirect("/login?next=/account");

  if (me.account_type === "business") {
    redirect("/business/dashboard");
  }

  const savedIds = await fetchSavedIds();

  return (
    <div className="mx-auto max-w-4xl px-5 md:px-8 pt-12 md:pt-16 pb-24">
      <div className="eyebrow">Account</div>
      <h1 className="display text-4xl md:text-5xl mt-3">
        Hi, {me.display_name.split(" ")[0]}.
      </h1>

      <div className="mt-12 grid md:grid-cols-2 gap-5">
        <Card title="Saved restaurants" value={`${savedIds.length}`}>
          <Link
            href="/saved"
            className="text-sm text-ink-500 hover:text-ink-900 underline"
          >
            View library →
          </Link>
        </Card>
        <Card title="Email" value={me.email}>
          <span className="text-sm text-ink-500">
            Member since {new Date(me.created_at).toLocaleDateString("en-AU", {
              month: "long",
              year: "numeric",
            })}
          </span>
        </Card>
      </div>

      <div className="mt-12 border-t hairline pt-8">
        <h2 className="eyebrow mb-4">Account actions</h2>
        <form action="/api/auth/logout" method="post">
          <button
            type="submit"
            className="text-sm text-accent hover:underline underline-offset-4"
          >
            Sign out
          </button>
        </form>
      </div>
    </div>
  );
}

function Card({
  title,
  value,
  children,
}: {
  title: string;
  value: string;
  children?: React.ReactNode;
}) {
  return (
    <div className="border hairline rounded-2xl p-6 bg-white">
      <div className="eyebrow mb-2">{title}</div>
      <div className="display text-3xl">{value}</div>
      <div className="mt-4">{children}</div>
    </div>
  );
}
