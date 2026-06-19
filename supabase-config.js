// ============================================
// 234estate — Supabase config
// Fill in your own project values below.
// Find them in: Supabase Dashboard → Project Settings → API
// ============================================
const SUPABASE_URL = 'https://ptutowhbcrweluojmpmg.supabase.co';
const SUPABASE_ANON_KEY = 'sb_publishable_qXWnqpp0kZYiLsmUOm1a2Q_keJobqLU';

const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
