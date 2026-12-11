// Overlap 工作流引擎：由 pg_cron 每 5 分鐘呼叫一次。
// 1) 依各投票的自動化設定，把該寄的信排進 outbox（以 dedupe_key 保證不重複）
// 2) 把 outbox 裡 queued 的信用 SMTP 寄出（寄件人：日南稻站的信箱）
// 寄件設定只讀 Overlap 專用的 Secrets，與借書系統（rinan-library-mail 的 GMAIL_*）互不影響：
//   OVERLAP_SMTP_USER  寄件信箱
//   OVERLAP_SMTP_PASS  該信箱的應用程式密碼（建議為 Overlap 另外產生一組）
// 選填：OVERLAP_SMTP_HOST（預設 smtp.gmail.com）、OVERLAP_SMTP_PORT（預設 465）、OVERLAP_MAIL_FROM_NAME、OVERLAP_SITE_URL
// 呼叫驗證：x-tick-secret 標頭需等於 Vault 裡的 overlap_tick_secret（由資料庫產生，見 supabase/cron.sql）
import { createClient } from "npm:@supabase/supabase-js@2";
import nodemailer from "npm:nodemailer@6.9.16";

const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});
const SITE = (Deno.env.get("OVERLAP_SITE_URL") || "https://overlap-scheduler-five.vercel.app").replace(/\/$/, "");
const SMTP_USER = Deno.env.get("OVERLAP_SMTP_USER") || "";
const SMTP_PASS = (Deno.env.get("OVERLAP_SMTP_PASS") || "").replace(/\s+/g, "");
const PORT = Number(Deno.env.get("OVERLAP_SMTP_PORT") || 465);
const FROM_NAME = Deno.env.get("OVERLAP_MAIL_FROM_NAME") || "日南稻站｜Overlap 疊時";
const LOGO = "https://www.rinancommons.com/images/rinan-commons-circle-logo.png";
const mailer = SMTP_USER && SMTP_PASS
  ? nodemailer.createTransport({ host: Deno.env.get("OVERLAP_SMTP_HOST") || "smtp.gmail.com", port: PORT, secure: PORT === 465, auth: { user: SMTP_USER, pass: SMTP_PASS } })
  : null;
const WD = ["日", "一", "二", "三", "四", "五", "六"];
const pad = (n: number) => String(n).padStart(2, "0");

type Poll = {
  id: string; title: string; start_date: string; days: number; from_hour: number; to_hour: number;
  tz: string; expected: number; deadline: string; confirmed: { d: number; s: number; len: number } | null;
  automation: any; created_at: string; host_hash: string; host_email: string | null;
};
type Resp = { pid: string; name: string; g: string };

/* ---------- time helpers ---------- */
function dayOf(p: Poll, i: number) {
  const [y, m, d] = p.start_date.split("-").map(Number);
  return new Date(Date.UTC(y, m - 1, d + i));
}
function label(p: Poll, w: { d: number; s: number; len: number }) {
  const dt = dayOf(p, w.d);
  const t = (s: number) => { const m = p.from_hour * 60 + s * 30; return `${pad(Math.floor(m / 60))}:${m % 60 ? "30" : "00"}`; };
  return `週${WD[dt.getUTCDay()]} ${dt.getUTCMonth() + 1}/${dt.getUTCDate()} ${t(w.s)}–${t(w.s + w.len)}（${p.tz}）`;
}
function tzOffsetMs(utcMs: number, tz: string) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone: tz, hourCycle: "h23", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit",
  }).formatToParts(new Date(utcMs));
  const g = (t: string) => Number(parts.find((x) => x.type === t)!.value);
  return Date.UTC(g("year"), g("month") - 1, g("day"), g("hour"), g("minute"), g("second")) - utcMs;
}
function startUtcMs(p: Poll, w: { d: number; s: number }) {
  const dt = dayOf(p, w.d);
  const minutes = p.from_hour * 60 + w.s * 30;
  const guess = Date.UTC(dt.getUTCFullYear(), dt.getUTCMonth(), dt.getUTCDate(), 0, minutes);
  return guess - tzOffsetMs(guess - tzOffsetMs(guess, p.tz), p.tz);
}
function deadlineMs(p: Poll) {
  if (!p.deadline) return null;
  const m = p.deadline.match(/^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})/);
  if (!m) return null;
  const guess = Date.UTC(+m[1], +m[2] - 1, +m[3], +m[4], +m[5]);
  return guess - tzOffsetMs(guess, p.tz);
}

/* ---------- ranking（與前端相同的規則） ---------- */
function bestWindow(p: Poll, rs: Resp[], lenSlots = 2) {
  const n = (p.to_hour - p.from_hour) * 2;
  let best: { d: number; s: number; len: number; can: number; hard: number; total: number; no: string[] } | null = null;
  for (let d = 0; d < p.days; d++) for (let s = 0; s + lenSlots <= n; s++) {
    let can = 0, hard = 0; const no: string[] = [];
    for (const r of rs) {
      let all = true, hardAll = true;
      for (let k = 0; k < lenSlots; k++) {
        const v = r.g.charCodeAt(d * n + s + k) - 48;
        if (v === 0) { all = false; hardAll = false; break; }
        if (v === 2) hardAll = false;
      }
      if (all) { can++; if (hardAll) hard++; } else no.push(r.name);
    }
    const w = { d, s, len: lenSlots, can, hard, total: rs.length, no };
    if (can > 0 && (!best || can > best.can || (can === best.can && hard > best.hard))) best = w;
  }
  return best;
}

/* ---------- email ---------- */
const link = (p: Poll, extra = "") => `${SITE}/#p-${p.id}${extra}`;
const btn = (href: string, text: string) =>
  `<p><a href="${href}" style="background:#0B7285;color:#fff;padding:10px 18px;border-radius:8px;text-decoration:none;display:inline-block">${text}</a></p>`;
const esc = (s: string) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]!));

function ics(p: Poll) {
  const c = p.confirmed!;
  const s0 = startUtcMs(p, c), s1 = s0 + c.len * 30 * 60000;
  const f = (ms: number) => new Date(ms).toISOString().replace(/[-:]/g, "").replace(/\.\d{3}/, "");
  return ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Overlap//Poll//ZH", "BEGIN:VEVENT", `UID:${p.id}@overlap`,
    `DTSTAMP:${f(Date.now())}`, `DTSTART:${f(s0)}`, `DTEND:${f(s1)}`, `SUMMARY:${p.title.replace(/[\r\n,;]/g, " ")}`, "END:VEVENT", "END:VCALENDAR"].join("\r\n");
}

function render(kind: string, p: Poll, row: any): { subject: string; html: string; attach?: boolean } {
  const t = esc(p.title), tok = row.payload?.token;
  switch (kind) {
    case "invite":
      return { subject: `邀請你填寫時間：${p.title}`, html: `<p>${esc(row.to_name || "你好")}，</p><p>請選出你有空的時間，不需要註冊，約 30 秒。</p>${btn(link(p, tok ? `-${tok}` : ""), "填寫我的時間")}` };
    case "nudge":
      return { subject: `提醒：還差你的時間 — ${p.title}`, html: `<p>「${t}」還在等你的回覆。</p>${btn(link(p, tok ? `-${tok}` : ""), "現在填寫")}` };
    case "verify":
      return { subject: `確認你的信箱 — ${p.title}`, html: `<p>點下面的按鈕完成信箱綁定，之後會收到「${t}」的確認與提醒。</p>${btn(`${SITE}/#verify-${tok}`, "確認信箱")}` };
    case "proposal":
      return { subject: `已有最佳時段 — ${p.title}`, html: `<p>「${t}」的回覆已到齊。</p><p><b>${esc(row.payload.label)}</b><br>${row.payload.can} / ${row.payload.total} 人可出席${row.payload.no.length ? `；缺席：${esc(row.payload.no.join("、"))}` : ""}</p>${btn(link(p), "前往確認")}` };
    case "confirmed":
      return { subject: `已確認：${p.title}`, attach: true, html: `<p>「${t}」時間已確認：</p><p><b>${esc(label(p, p.confirmed!))}</b></p><p>附件是行事曆檔，開啟即可加入。</p>${btn(link(p), "查看投票頁")}` };
    case "reminder_1d":
    case "reminder_15m":
      return { subject: `${kind === "reminder_1d" ? "明天" : "15 分鐘後"}開會：${p.title}`, attach: true, html: `<p><b>${esc(label(p, p.confirmed!))}</b></p>${btn(link(p), "查看詳情")}` };
    case "followup":
      return { subject: `會後跟進：${p.title}`, html: `<p>「${t}」結束了。要排下一次嗎？</p>${btn(`${SITE}/#home`, "建立新的投票")}` };
    default:
      return { subject: p.title, html: "" };
  }
}

async function send(row: any, p: Poll) {
  const m = render(row.kind, p, row);
  const html = `<div style="background:#f2f0eb;padding:24px 12px;font-family:Arial,'Noto Sans TC','Microsoft JhengHei',sans-serif"><div style="max-width:560px;margin:0 auto;background:#fff;border:1px solid #dedbd3;border-radius:20px;overflow:hidden">`
    + `<div style="padding:20px 24px;border-bottom:1px solid #e7e3da"><img src="${LOGO}" width="44" height="44" alt="" style="vertical-align:middle;border-radius:50%;object-fit:cover;margin-right:10px"><b style="font-size:17px;vertical-align:middle;color:#231f20">日南稻站｜揪時間</b></div>`
    + `<div style="padding:24px;font-size:15px;line-height:1.8;color:#231f20">${m.html}</div>`
    + `<div style="padding:16px 24px;background:#faf9f5;border-top:1px solid #e7e3da;font-size:12px;line-height:1.8;color:#6b675f">這封信由日南稻站的時間調查工具 Overlap 寄出。不想再收到？打開投票頁的「通知與信箱」按「不要再寄給我」。</div></div></div>`;
  await mailer!.sendMail({
    from: { name: FROM_NAME, address: SMTP_USER }, to: row.to_email, subject: m.subject, html, text: m.html.replace(/<a href="([^"]+)"[^>]*>([^<]*)<\/a>/g, "$2：$1 ").replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim(),
    attachments: m.attach && p.confirmed ? [{ filename: "event.ics", content: ics(p), contentType: "text/calendar; charset=utf-8" }] : undefined,
  });
}

/* ---------- workflows ---------- */
async function enqueue(rows: any[]) {
  if (!rows.length) return;
  // dedupe_key 唯一：已存在就略過，重跑 tick 不會重複寄
  await sb.from("outbox").upsert(rows, { onConflict: "dedupe_key", ignoreDuplicates: true });
}

async function runWorkflows() {
  const now = Date.now();
  const { data: polls } = await sb.from("polls").select("*").gt("created_at", new Date(now - 90 * 864e5).toISOString());
  for (const p of (polls ?? []) as Poll[]) {
    const a = p.automation ?? {};
    const { data: rs } = await sb.from("responses").select("pid,name,g").eq("poll_id", p.id);
    const resp = (rs ?? []) as Resp[];
    const { data: inv } = await sb.from("invites").select("*").eq("poll_id", p.id);
    const invites = (inv ?? []) as any[];
    const dl = deadlineMs(p);
    const closed = !!p.confirmed || (dl !== null && dl < now);

    // 自動催促：未填的人，每 after_h 小時一次，最多 max 次
    if (a.nudge?.on && !closed) {
      for (const i of invites.filter((x) => x.status === "invited" && x.nudge_count < (a.nudge.max ?? 3))) {
        const last = new Date(i.last_sent_at ?? i.invited_at).getTime();
        if (now - last < (a.nudge.after_h ?? 24) * 3600e3) continue;
        const tok = crypto.randomUUID().replace(/-/g, "").slice(0, 24);
        const hash = await sha(tok);
        const { error } = await sb.from("invites").update({ nudge_count: i.nudge_count + 1, last_sent_at: new Date().toISOString(), token_hash: hash })
          .eq("poll_id", p.id).eq("email", i.email).eq("nudge_count", i.nudge_count);
        if (!error) await enqueue([{ poll_id: p.id, kind: "nudge", to_email: i.email, to_name: i.name, payload: { token: tok }, dedupe_key: `nudge:${p.id}:${i.email}:${i.nudge_count + 1}` }]);
      }
    }

    // 到齊（或截止）時：提案給主辦人 / 自動確認
    const allIn = p.expected > 0 && resp.length >= p.expected;
    if (!p.confirmed && resp.length > 0 && (allIn || (dl !== null && dl < now))) {
      const w = bestWindow(p, resp, Math.max(1, Math.round((a.duration ?? 60) / 30)));
      if (w && a.autoconfirm?.on && w.can / w.total * 100 >= (a.autoconfirm.min_pct ?? 100)) {
        await sb.from("polls").update({ confirmed: { d: w.d, s: w.s, len: w.len, at: now, auto: true } }).eq("id", p.id).is("confirmed", null);
      } else if (w && a.propose?.on) {
        // 主辦人信箱在「通知」分頁設定，存在 polls.host_email（不會經由 get_poll 公開）
        if (p.host_email) await enqueue([{ poll_id: p.id, kind: "proposal", to_email: p.host_email, payload: { label: label(p, w), can: w.can, total: w.total, no: w.no }, dedupe_key: `proposal:${p.id}` }]);
      }
    }

    // 已確認：確認信、會前提醒、會後跟進
    if (p.confirmed) {
      const { data: subs } = await sb.from("subscribers").select("email,prefs").eq("poll_id", p.id).eq("verified", true);
      const mails = new Map<string, { name: string; remind: boolean; confirmed: boolean }>();
      for (const i of invites) mails.set(i.email, { name: i.name, remind: true, confirmed: true });
      for (const s of subs ?? []) mails.set(s.email, { name: "", remind: s.prefs?.remind !== false, confirmed: s.prefs?.confirmed !== false });
      const start = startUtcMs(p, p.confirmed), end = start + p.confirmed.len * 30 * 60000;
      for (const [email, m] of mails) {
        if (a.confirmed_mail?.on !== false && m.confirmed) await enqueue([{ poll_id: p.id, kind: "confirmed", to_email: email, to_name: m.name, dedupe_key: `confirmed:${p.id}:${email}` }]);
        if (a.remind?.on !== false && m.remind) {
          if (now >= start - 864e5 && now < start) await enqueue([{ poll_id: p.id, kind: "reminder_1d", to_email: email, to_name: m.name, dedupe_key: `r1d:${p.id}:${email}` }]);
          if (now >= start - 15 * 60e3 && now < start) await enqueue([{ poll_id: p.id, kind: "reminder_15m", to_email: email, to_name: m.name, dedupe_key: `r15:${p.id}:${email}` }]);
        }
        if (a.followup?.on && now >= end + 2 * 3600e3 && now < end + 3 * 864e5) await enqueue([{ poll_id: p.id, kind: "followup", to_email: email, to_name: m.name, dedupe_key: `fu:${p.id}:${email}` }]);
      }
    }
  }
}

async function sha(s: string) {
  const b = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s));
  return [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");
}

async function flush() {
  if (!mailer) return { sent: 0, failed: 0, mail: "not configured: OVERLAP_SMTP_USER / OVERLAP_SMTP_PASS missing" };
  // 卡在 sending 超過 10 分鐘（函式中途當掉）的信放回佇列
  await sb.from("outbox").update({ status: "queued" }).eq("status", "sending").lt("created_at", new Date(Date.now() - 10 * 60e3).toISOString());
  const { data: rows } = await sb.from("outbox").select("*").eq("status", "queued").order("created_at").limit(40);
  let sent = 0, failed = 0;
  for (const row of rows ?? []) {
    // 先搶到這封信（queued → sending）才寄，兩個同時執行的函式不會重複寄
    const { data: claimed } = await sb.from("outbox").update({ status: "sending" }).eq("id", row.id).eq("status", "queued").select("id");
    if (!claimed?.length) continue;
    const { data: p } = await sb.from("polls").select("*").eq("id", row.poll_id).maybeSingle();
    if (!p) { await sb.from("outbox").update({ status: "failed", error: "poll deleted" }).eq("id", row.id); continue; }
    try {
      await send(row, p as Poll);
      await sb.from("outbox").update({ status: "sent", sent_at: new Date().toISOString(), error: null }).eq("id", row.id);
      sent++;
    } catch (e) {
      const msg = String(e).slice(0, 300);
      // 帳密錯誤時整批停下，信留在佇列，修好後會自動補寄
      if (/auth|535|534|credential/i.test(msg)) {
        await sb.from("outbox").update({ status: "queued", error: msg }).eq("id", row.id);
        return { sent, failed, mail: "auth error: " + msg };
      }
      await sb.from("outbox").update({ status: "failed", error: msg }).eq("id", row.id);
      failed++;
    }
  }
  return { sent, failed, mail: "ok" };
}

Deno.serve(async (req) => {
  const given = req.headers.get("x-tick-secret") ?? "";
  if (!given) return new Response("forbidden", { status: 403 });
  const { data: ok } = await sb.rpc("overlap_tick_ok", { p: given });
  if (ok !== true) return new Response("forbidden", { status: 403 });
  // 寄信尚未設定時不跑工作流，避免催促次數被用掉卻沒寄出
  if (!mailer) return Response.json({ sent: 0, failed: 0, mail: "not configured: OVERLAP_SMTP_USER / OVERLAP_SMTP_PASS missing" });
  // 資料庫觸發的即時呼叫只寄信；每 5 分鐘的排程才跑工作流
  const body = await req.json().catch(() => ({}));
  if (body?.only !== "flush") await runWorkflows();
  return Response.json(await flush());
});
