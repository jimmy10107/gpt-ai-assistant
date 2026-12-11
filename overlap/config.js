// anon / publishable key 是公開金鑰，可以放在前端；
// 資料表的安全性由 supabase/schema.sql 的 RLS 與函式驗證負責。
window.OVERLAP_CONFIG = {
  url: "https://oikecalsogotyqtbivhw.supabase.co",
  anonKey: "sb_publishable_XkT2ZydYy0XZlNry4s1h4g_1DxCGdDk",
  // 寄信已由 Supabase 的 overlap-tick 寄出（OVERLAP_SMTP_* 設定）；關掉時網頁會顯示「寄信尚未開通」
  mailEnabled: true
};
