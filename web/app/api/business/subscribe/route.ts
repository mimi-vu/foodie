import { NextResponse } from "next/server";
import { api } from "@/lib/api";

export async function POST(req: Request) {
  let body: { plan?: "featured" | "spotlight" };
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  if (body.plan !== "featured" && body.plan !== "spotlight") {
    return NextResponse.json({ error: "Invalid plan" }, { status: 400 });
  }
  const r = await api<{ url: string; is_mock: boolean }>("/v1/business/subscribe", {
    method: "POST",
    body: JSON.stringify({ plan: body.plan }),
  });
  if (!r.data) {
    return NextResponse.json(
      { error: r.error ?? "Could not start checkout" },
      { status: r.status || 400 },
    );
  }
  return NextResponse.json(r.data);
}
