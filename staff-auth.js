import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm";

const config = window.GENQ_SUPABASE_CONFIG || {};
const configured = Boolean(config.url && config.publishableKey);
const supabase = configured ? createClient(config.url, config.publishableKey) : null;

export function hasSupabaseConfig() {
  return configured;
}

export function getSupabaseClient() {
  if (!configured) throw new Error("Sambungan Supabase belum disediakan.");
  return supabase;
}

export async function signIn(email, password) {
  if (!configured) throw new Error("Sambungan Supabase belum disediakan.");

  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) throw error;

  const { data: profile, error: profileError } = await supabase
    .from("staff_profiles")
    .select("role, is_active")
    .eq("user_id", data.user.id)
    .maybeSingle();

  if (profileError || !profile || !profile.is_active || !["staff", "editor"].includes(profile.role)) {
    await supabase.auth.signOut();
    throw new Error("Akaun ini belum diberi akses Ruang Staf. Hubungi IT/Marketing.");
  }

  return profile;
}

export async function requireStaffSession() {
  const curtain = document.querySelector("[data-auth-curtain]");
  const reveal = () => {
    document.documentElement.classList.remove("staff-protected");
    curtain?.remove();
  };

  if (!configured) {
    if (curtain) {
      curtain.innerHTML = '<div><strong>Login belum disambungkan</strong><p>Ruang Staf hanya akan dibuka selepas projek Supabase disediakan.</p><a href="staff-login.html">Ke halaman login</a></div>';
    }
    return null;
  }

  const { data: { session } } = await supabase.auth.getSession();
  if (!session) {
    window.location.replace(`staff-login.html?next=${encodeURIComponent(window.location.pathname + window.location.search)}`);
    return null;
  }

  const { data: profile, error } = await supabase
    .from("staff_profiles")
    .select("role, is_active")
    .eq("user_id", session.user.id)
    .maybeSingle();

  if (error || !profile || !profile.is_active || !["staff", "editor"].includes(profile.role)) {
    await supabase.auth.signOut();
    window.location.replace("staff-login.html?status=no-access");
    return null;
  }

  reveal();
  return { email: session.user.email, role: profile.role };
}

export async function signOut() {
  if (supabase) await supabase.auth.signOut();
  window.location.replace("staff-login.html");
}
