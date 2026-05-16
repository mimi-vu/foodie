import { NextResponse } from "next/server";
import { api } from "@/lib/api";

async function call(method: "POST" | "DELETE", id: string) {
  const r = await api(`/v1/places/${encodeURIComponent(id)}/save`, { method });
  if (r.status === 401) {
    return NextResponse.json({ error: "Sign in required" }, { status: 401 });
  }
  if (r.status >= 400) {
    return NextResponse.json(
      { error: r.error ?? "Could not update save" },
      { status: r.status },
    );
  }
  return NextResponse.json({ ok: true });
}

export async function POST(_req: Request, { params }: { params: { id: string } }) {
  return call("POST", params.id);
}

export async function DELETE(_req: Request, { params }: { params: { id: string } }) {
  return call("DELETE", params.id);
}
