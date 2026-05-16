// Server-side fetch helper. Forwards the user's access token cookie when present.
import { cookies } from "next/headers";
import type { Place, User, BusinessProfile, TokenResponse } from "./types";

export const BACKEND_URL = process.env.BACKEND_URL ?? "http://localhost:8000";

export const ACCESS_COOKIE = "foodie_access";
export const REFRESH_COOKIE = "foodie_refresh";

interface FetchOptions extends RequestInit {
  authed?: boolean;
  /** Override the bearer token (e.g. just after login). */
  bearer?: string;
  /** Throw on non-2xx if true (default false — return the parsed body either way). */
  throwOnError?: boolean;
}

export async function api<T = unknown>(
  path: string,
  opts: FetchOptions = {},
): Promise<{ status: number; data: T | null; error: string | null }> {
  const url = `${BACKEND_URL}${path}`;
  const headers = new Headers(opts.headers);
  headers.set("Content-Type", "application/json");

  if (opts.bearer) {
    headers.set("Authorization", `Bearer ${opts.bearer}`);
  } else if (opts.authed !== false) {
    const token = cookies().get(ACCESS_COOKIE)?.value;
    if (token) headers.set("Authorization", `Bearer ${token}`);
  }

  let res: Response;
  try {
    res = await fetch(url, {
      ...opts,
      headers,
      cache: opts.cache ?? "no-store",
    });
  } catch (e) {
    return {
      status: 0,
      data: null,
      error: `Could not reach backend at ${BACKEND_URL}. Is it running?`,
    };
  }

  let body: unknown = null;
  const text = await res.text();
  if (text) {
    try {
      body = JSON.parse(text);
    } catch {
      body = { detail: text };
    }
  }

  if (!res.ok) {
    const err =
      (body && typeof body === "object" && "detail" in body
        ? (body as { detail: unknown }).detail
        : `Request failed: ${res.status}`) ?? "Request failed";
    return { status: res.status, data: null, error: String(err) };
  }
  return { status: res.status, data: body as T, error: null };
}

// Convenience wrappers used by server components / BFF routes.

// Mock fallback so the site demos without the backend running.
// Import is type-safe via TS resolveJsonModule.
import mockPlaces from "./mock_places.json";
const mockPlacesTyped = mockPlaces as unknown as Place[];

export async function fetchPlaces(query?: Record<string, string | number | undefined>) {
  const qs = new URLSearchParams();
  Object.entries(query ?? {}).forEach(([k, v]) => {
    if (v !== undefined && v !== "") qs.set(k, String(v));
  });
  const suffix = qs.toString() ? `?${qs.toString()}` : "";
  const r = await api<Place[]>(`/v1/places${suffix}`, { authed: false });
  if (r.data && r.data.length > 0) return r.data;
  // Fallback when the backend is unreachable / empty — keeps the demo alive.
  return filterMockPlaces(query);
}

export async function fetchPlace(id: string) {
  const r = await api<Place>(`/v1/places/${id}`, { authed: false });
  if (r.data) return r.data;
  return mockPlacesTyped.find((p) => p.id === id) ?? null;
}

function filterMockPlaces(
  query?: Record<string, string | number | undefined>,
): Place[] {
  let out = [...mockPlacesTyped];
  const cuisines = (query?.cuisines as string | undefined)?.split(",").filter(Boolean);
  const price = (query?.price as string | undefined)
    ?.split(",")
    .filter(Boolean)
    .map(Number);
  const minTrend = Number(query?.min_trend ?? 0);
  const q = (query?.q as string | undefined)?.toLowerCase();

  if (cuisines && cuisines.length) {
    out = out.filter((p) => p.cuisines.some((c) => cuisines.includes(c)));
  }
  if (price && price.length) {
    out = out.filter((p) => price.includes(p.priceTier));
  }
  if (minTrend > 0) {
    out = out.filter((p) => p.trendScore >= minTrend);
  }
  if (q) {
    out = out.filter(
      (p) =>
        p.name.toLowerCase().includes(q) ||
        p.neighborhood.toLowerCase().includes(q) ||
        p.summary.toLowerCase().includes(q) ||
        p.cuisines.some((c) => c.toLowerCase().includes(q)) ||
        p.dishes.some((d) => d.name.toLowerCase().includes(q)),
    );
  }
  const sort = query?.sort ?? "trending";
  if (sort === "rating") out.sort((a, b) => b.rating - a.rating);
  else if (sort === "mentions")
    out.sort((a, b) => b.socialMentions - a.socialMentions);
  else out.sort((a, b) => b.trendScore - a.trendScore);
  return out;
}

export async function fetchMe(): Promise<User | null> {
  const r = await api<User>("/v1/auth/me");
  return r.status === 200 ? r.data : null;
}

export async function fetchMyBusiness(): Promise<BusinessProfile | null> {
  const r = await api<BusinessProfile>("/v1/business/me");
  return r.status === 200 ? r.data : null;
}

export async function fetchSavedIds(): Promise<string[]> {
  const r = await api<string[]>("/v1/me/saves/ids");
  return r.data ?? [];
}

export async function fetchSaved(): Promise<Place[]> {
  const r = await api<Place[]>("/v1/me/saves");
  return r.data ?? [];
}

export type { Place, User, BusinessProfile, TokenResponse };
