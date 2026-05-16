import { NextResponse } from "next/server";
import { api } from "@/lib/api";
import { setAuthCookies } from "@/lib/auth";
import type { TokenResponse } from "@/lib/types";

export async function POST(req: Request) {
  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  const required = ["email", "password", "display_name", "business_name"] as const;
  for (const k of required) {
    if (!body[k]) {
      return NextResponse.json(
        { error: `Missing field: ${k}` },
        { status: 400 },
      );
    }
  }
  if (typeof body.password !== "string" || body.password.length < 8) {
    return NextResponse.json(
      { error: "Password must be at least 8 characters." },
      { status: 400 },
    );
  }

  const r = await api<TokenResponse>("/v1/business/signup", {
    method: "POST",
    authed: false,
    body: JSON.stringify(body),
  });
  if (!r.data) {
    return NextResponse.json(
      { error: r.error ?? "Could not create business account" },
      { status: r.status || 400 },
    );
  }
  setAuthCookies(r.data);
  return NextResponse.json({ ok: true });
}
