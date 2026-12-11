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

1. 建立 Supabase 專案，在 SQL Editor 依序執行 `supabase/schema.sql`、`supabase/notifications.sql`。
2. 把 Project URL 與 anon（publishable）key 填進 `config.js`。anon key 是公開金鑰，可以進版控。
3. 在 Vercel 匯入此 repo，**Root Directory 設為 `overlap`**，Framework 選 Other，不需要 build 指令。
4. 打開部署網址，建立一個投票測試。

## 通知與工作流（寄信）

介面分四個分頁：**填寫**（像 when2meet 的極簡頁）、**結果**（熱度圖與最佳時段）、**通知與信箱**（綁定信箱、邀請與追蹤）、**工作流**（自動化開關與寄信紀錄）。沒有設定 `config.js` 時，網站會以示範模式執行，信件只會被記錄、不會寄出。

要真的寄信：

1. 申請 [Resend](https://resend.com) 帳號與 API key（並驗證寄件網域）。
2. 部署 Edge Function：`supabase functions deploy tick --no-verify-jwt`
3. 設定密鑰：
   ```
   supabase secrets set RESEND_API_KEY=... MAIL_FROM="Overlap <noreply@你的網域>" SITE_URL=https://你的網站 TICK_SECRET=<隨機長字串>
   ```
4. 用 pg_cron 每 5 分鐘呼叫一次（在 SQL Editor 執行，先啟用 `pg_cron` 與 `pg_net` 擴充）：
   ```sql
   select cron.schedule('overlap-tick', '*/5 * * * *', $$
     select net.http_post(
       url := 'https://<project-ref>.supabase.co/functions/v1/tick',
       headers := jsonb_build_object('x-tick-secret', '<TICK_SECRET>'));
   $$);
   ```

`tick` 每次先依各投票的設定把該寄的信排進 `outbox`（`dedupe_key` 唯一，重跑不會重複寄），再逐封寄出並標記狀態。支援：邀請信、自動催促、到齊提案、到齊自動確認、確認信（附 .ics）、會前 1 天與 15 分鐘提醒、會後跟進。

## 已知限制

- 主辦權限綁在建立者的瀏覽器。換裝置或清除瀏覽器資料後就無法確認或刪除該投票。
- 任何人拿到連結都能填，沒有人數以外的濫用防護。公開上線前建議加上建立投票的頻率限制（例如在函式內計數，或前面加 Cloudflare Turnstile）。
- 尚未串接 Google／Outlook 行事曆（衝突偵測與自動重排）與 LINE／Slack，介面上標為「即將推出」。
- 寄信流程還沒有對真實的 Resend 與 Supabase 測試過；請先用自己的信箱跑一輪再對外使用。
- 主辦人的最佳時段提案需要在「通知」分頁先設定主辦人信箱。
- Realtime Broadcast 只是「有變動」的提示，資料本身一律重新用 `get_poll` 讀取，所以訊息掉了也只是晚幾秒更新。

## 寄信（日南稻站信箱）

- Edge Function `overlap-tick`（原始碼 `supabase/functions/tick/index.ts`）由 pg_cron 每 5 分鐘呼叫（`supabase/cron.sql`）。
- 呼叫密鑰由資料庫產生並存在 Vault（`overlap_tick_secret`），不在程式碼裡。
- 在 Supabase → Edge Functions → Secrets 設定 Overlap 專用的 `OVERLAP_SMTP_USER`（寄件信箱）與 `OVERLAP_SMTP_PASS`（應用程式密碼），和借書系統的 `GMAIL_*` 分開。選填 `OVERLAP_MAIL_FROM_NAME`、`OVERLAP_SMTP_HOST`、`OVERLAP_SMTP_PORT`。未設定時函式不寄信、也不跑工作流。
- 確認能寄出後，把 `config.js` 加上 `mailEnabled: true`，網頁上的「尚未開通」提示才會消失。

### 即時寄信
`supabase/instant.sql`：outbox 一有新信，資料庫觸發器就用 pg_net 叫 overlap-tick（`{"only":"flush"}`，只寄信），通常幾秒內寄出；每 5 分鐘的排程照常跑工作流並補寄。寄信前先把信從 queued 改成 sending（搶到才寄），兩個同時執行的函式不會重複寄。
