# Overlap 疊時（免註冊版）

多人即時排時間的靜態網站：前端是單一 `index.html`，資料放在 Supabase，部署在 Vercel。參與者不需要註冊，打開連結就能填。

## 運作方式

- 資料表 `polls`、`responses` 開啟 RLS 且**沒有任何 policy**，匿名使用者無法直接讀寫。
- 所有存取都走 `supabase/schema.sql` 裡的 `SECURITY DEFINER` 函式：
  - 投票 id 是隨機字串，知道連結才讀得到。
  - 主辦人密鑰（host key）只存在建立者的瀏覽器，資料庫只存雜湊；確認時間、刪除投票都需要它。
  - 每位參與者有自己的 `pid` 與密鑰，只能改自己的回覆。
- 即時同步：寫入後用 Supabase Realtime Broadcast 通知同一投票的其他人重新讀取，另有每 20 秒一次的備援輪詢。

## 部署

1. 建立 Supabase 專案，在 SQL Editor 執行 `supabase/schema.sql`。
2. 把 Project URL 與 anon（publishable）key 填進 `config.js`。anon key 是公開金鑰，可以進版控。
3. 在 Vercel 匯入此 repo，**Root Directory 設為 `overlap`**，Framework 選 Other，不需要 build 指令。
4. 打開部署網址，建立一個投票測試。

## 已知限制

- 主辦權限綁在建立者的瀏覽器。換裝置或清除瀏覽器資料後就無法確認或刪除該投票。
- 任何人拿到連結都能填，沒有人數以外的濫用防護。公開上線前建議加上建立投票的頻率限制（例如在函式內計數，或前面加 Cloudflare Turnstile）。
- 這一版沒有寄信、自動催促與寫入行事曆；下一步可以用 Supabase Edge Functions 加排程（pg_cron）處理。
- Realtime Broadcast 只是「有變動」的提示，資料本身一律重新用 `get_poll` 讀取，所以訊息掉了也只是晚幾秒更新。
