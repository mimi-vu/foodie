import { NextResponse } from "next/server";
import { clearAuthCookies } from "@/lib/auth";

export async function POST(req: Request) {
  clearAuthCookies();
  // Form post (no fetch) → bounce home so the user sees the logged-out shell.
  const url = new URL("/", req.url);
  return NextResponse.redirect(url, { status: 303 });
}
