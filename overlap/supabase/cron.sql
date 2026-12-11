-- Overlap：每 5 分鐘呼叫 Edge Function overlap-tick（寄信與工作流）。
-- 呼叫用的密鑰在資料庫內產生並存在 Vault，不會出現在程式碼或聊天紀錄中。
create extension if not exists pg_cron;
create extension if not exists pg_net;

do $$ begin
  if not exists (select 1 from vault.secrets where name = 'overlap_tick_secret') then
    perform vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), 'overlap_tick_secret', 'Overlap: auth for the overlap-tick edge function');
  end if;
end $$;

create or replace function public.overlap_tick_ok(p text) returns boolean
language sql security definer set search_path = '' as $$
  select exists (select 1 from vault.decrypted_secrets where name = 'overlap_tick_secret' and decrypted_secret = p)
$$;
revoke all on function public.overlap_tick_ok(text) from public, anon, authenticated;
grant execute on function public.overlap_tick_ok(text) to service_role;

select cron.unschedule('overlap-tick') where exists (select 1 from cron.job where jobname = 'overlap-tick');
select cron.schedule('overlap-tick', '*/5 * * * *', $job$
  select net.http_post(
    url := 'https://oikecalsogotyqtbivhw.supabase.co/functions/v1/overlap-tick',
    headers := jsonb_build_object('Content-Type', 'application/json',
      'x-tick-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'overlap_tick_secret')),
    body := '{}'::jsonb, timeout_milliseconds := 60000)
$job$);
