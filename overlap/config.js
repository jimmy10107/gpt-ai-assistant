// 建立 Supabase 專案後填入。anon key 是公開金鑰，可以放在前端；
// 資料表的安全性由 supabase/schema.sql 的 RLS 與函式驗證負責。
window.OVERLAP_CONFIG = {
  url: "",      // 例如 https://xxxxxxxx.supabase.co
  anonKey: ""   // Project Settings → API → anon / publishable key
};
