import { NextResponse } from "next/server";
import { api } from "@/lib/api";
import { setAuthCookies } from "@/lib/auth";
import type { TokenResponse } from "@/lib/types";

export async function POST(req: Request) {
  let body: { email?: string; password?: string };
  try {
    body = await req.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }
  if (!body.email || !body.password) {
    return NextResponse.json(
      { error: "Email and password are required." },
      { status: 400 },
    );
  }

  const r = await api<TokenResponse>("/v1/auth/login", {
    method: "POST",
    authed: false,
    body: JSON.stringify({ email: body.email, password: body.password }),
  });

  if (!r.data) {
    return NextResponse.json(
      { error: r.error ?? "Invalid email or password" },
      { status: r.status || 401 },
    );
  }
  setAuthCookies(r.data);
  return NextResponse.json({ ok: true });
}
