import { NextResponse } from "next/server";
import { api } from "@/lib/api";

export async function POST() {
  const r = await api<{ url: string; is_mock: boolean }>("/v1/business/portal", {
    method: "POST",
  });
  if (!r.data) {
    return NextResponse.json(
      { error: r.error ?? "Could not open billing portal" },
      { status: r.status || 400 },
    );
  }
  return NextResponse.json(r.data);
}
