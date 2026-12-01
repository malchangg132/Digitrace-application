
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const jsonResponse = (data: unknown, status = 200) =>
    new Response(JSON.stringify(data), {
      status,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    });

  let authUserId: string | null = null;

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    const authorization = req.headers.get("Authorization");

    if (!authorization) {
      return jsonResponse({ error: "Token tidak ditemukan." }, 401);
    }

    // Memastikan pemanggil sudah login
    const supabaseAuth = createClient(supabaseUrl, anonKey, {
      global: {
        headers: { Authorization: authorization },
      },
    });

    const {
      data: { user: pemanggil },
      error: authError,
    } = await supabaseAuth.auth.getUser();

    if (authError || !pemanggil) {
      return jsonResponse({ error: "Sesi login tidak valid." }, 401);
    }

    // Client khusus server
    const adminDb = createClient(supabaseUrl, serviceRoleKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    // Memastikan pemanggil benar-benar admin
    const { data: admin, error: adminError } = await adminDb
      .from("admin")
      .select("id_admin")
      .eq("auth_user_id", pemanggil.id)
      .maybeSingle();

    if (adminError || !admin) {
      return jsonResponse({ error: "Hanya admin yang boleh membuat akun." }, 403);
    }

    const body = await req.json();

    const {
      jenisAkun,
      nama,
      email,
      password,
      nip,
      jabatan,
    } = body;

    if (
      !["user", "guru"].includes(jenisAkun) ||
      !nama?.trim() ||
      !email?.trim() ||
      !password ||
      password.length < 6
    ) {
      return jsonResponse({ error: "Data akun tidak valid." }, 400);
    }

    if (jenisAkun === "guru" && (!nip?.trim() || !jabatan?.trim())) {
      return jsonResponse({ error: "NIP dan jabatan wajib diisi." }, 400);
    }

    // Membuat akun di Supabase Auth
    const { data: authData, error: createError } =
      await adminDb.auth.admin.createUser({
        email: email.trim(),
        password,
        email_confirm: true,
      });

    if (createError || !authData.user) {
      return jsonResponse({
        error: createError?.message ?? "Gagal membuat akun Auth.",
      }, 400);
    }

    authUserId = authData.user.id;

    // Menyimpan profil dan UID Auth ke tabel
    let insertError;

    if (jenisAkun === "user") {
      const result = await adminDb.from("user").insert({
        nama_user: nama.trim(),
        email_user: email.trim(),
        auth_user_id: authUserId,
      });

      insertError = result.error;
    } else {
      const result = await adminDb.from("guru").insert({
        nama_guru: nama.trim(),
        Email_guru: email.trim(),
        NIP: nip.trim(),
        jabatan: jabatan.trim(),
        auth_user_id: authUserId,
      });

      insertError = result.error;
    }

    // Jika penyimpanan profil gagal, hapus akun Auth yang baru dibuat
    if (insertError) {
      await adminDb.auth.admin.deleteUser(authUserId);
      return jsonResponse({ error: insertError.message }, 400);
    }

    return jsonResponse({
      message: "Akun berhasil dibuat.",
      auth_user_id: authUserId,
    });
  } catch (error) {
    return jsonResponse({
      error: error instanceof Error ? error.message : "Terjadi kesalahan.",
    }, 500);
  }
});
