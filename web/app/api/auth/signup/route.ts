import { NextResponse } from "next/server";
import { api } from "@/lib/api";
import { setAuthCookies } from "@/lib/auth";
import type { TokenResponse } from "@/lib/types";

export async function POST(req: Request) {
  let body: { email?: string; password?: string; display_name?: string };
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  if (!body.email || !body.password || !body.display_name) {
    return NextResponse.json(
      { error: "Name, email and password are required." },
      { status: 400 },
    );
  }
  if (body.password.length < 8) {
    return NextResponse.json(
      { error: "Password must be at least 8 characters." },
      { status: 400 },
    );
  }

  const r = await api<TokenResponse>("/v1/auth/signup", {
    method: "POST",
    authed: false,
    body: JSON.stringify(body),
  });

  if (!r.data) {
    return NextResponse.json(
      { error: r.error ?? "Could not create account" },
      { status: r.status || 400 },
    );
  }
  setAuthCookies(r.data);
  return NextResponse.json({ ok: true });
}
