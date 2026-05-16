import { NextResponse } from "next/server";
import { api } from "@/lib/api";

export async function POST(req: Request) {
  let body: { place_id?: string };
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  if (!body.place_id) {
    return NextResponse.json({ error: "place_id is required" }, { status: 400 });
  }
  const r = await api("/v1/business/claim", {
    method: "POST",
    body: JSON.stringify({ place_id: body.place_id }),
  });
  if (r.status === 401) {
    return NextResponse.json({ error: "Sign in required" }, { status: 401 });
  }
  if (r.status >= 400) {
    return NextResponse.json(
      { error: r.error ?? "Could not claim place" },
      { status: r.status },
    );
  }
  return NextResponse.json({ ok: true });
}
