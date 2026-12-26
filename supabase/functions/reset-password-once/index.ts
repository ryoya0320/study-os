import { createClient } from "jsr:@supabase/supabase-js@2";

const CODE_HASH = "910c5fad46d566f5fbb0975dec93ded111a5b080afb1cc9633ec4417246503f1";
const cors = {
  "Access-Control-Allow-Origin": "https://ryoya0320.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS"
};

async function sha256(value: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return [...new Uint8Array(digest)].map((byte) => byte.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (request.method !== "POST") return Response.json({ ok: false }, { status: 405, headers: cors });
  const { code, password } = await request.json().catch(() => ({}));
  if (typeof code !== "string" || typeof password !== "string" || password.length < 8 || password.length > 128) {
    return Response.json({ ok: false }, { status: 400, headers: cors });
  }
  if ((await sha256(code)) !== CODE_HASH) return Response.json({ ok: false }, { status: 403, headers: cors });
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data, error } = await admin.auth.admin.listUsers({ page: 1, perPage: 2 });
  if (error || data.users.length !== 1) return Response.json({ ok: false }, { status: 409, headers: cors });
  const { error: updateError } = await admin.auth.admin.updateUserById(data.users[0].id, { password });
  if (updateError) return Response.json({ ok: false }, { status: 500, headers: cors });
  return Response.json({ ok: true }, { headers: cors });
});
