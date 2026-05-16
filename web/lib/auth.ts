// Helpers for setting/clearing the auth cookies from BFF routes.
import { cookies } from "next/headers";
import type { TokenResponse } from "./types";
import { ACCESS_COOKIE, REFRESH_COOKIE } from "./api";

const ACCESS_TTL_SECONDS = 30 * 60; // mirrors backend access TTL
const REFRESH_TTL_SECONDS = 30 * 24 * 60 * 60;

export function setAuthCookies(tokens: TokenResponse) {
  const jar = cookies();
  const secure = process.env.NODE_ENV === "production";
  jar.set(ACCESS_COOKIE, tokens.access_token, {
    httpOnly: true,
    secure,
    sameSite: "lax",
    path: "/",
    maxAge: tokens.expires_in ?? ACCESS_TTL_SECONDS,
  });
  jar.set(REFRESH_COOKIE, tokens.refresh_token, {
    httpOnly: true,
    secure,
    sameSite: "lax",
    path: "/",
    maxAge: REFRESH_TTL_SECONDS,
  });
}

export function clearAuthCookies() {
  const jar = cookies();
  jar.delete(ACCESS_COOKIE);
  jar.delete(REFRESH_COOKIE);
}

export { cn } from "./cn";
