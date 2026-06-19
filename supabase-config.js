// ============================================
// 234estate — Supabase config
// Fill in your own project values below.
// Find them in: Supabase Dashboard → Project Settings → API
// ============================================
const SUPABASE_URL = 'https://YOUR-PROJECT-REF.supabase.co';
const SUPABASE_ANON_KEY = 'YOUR-ANON-PUBLIC-KEY';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
