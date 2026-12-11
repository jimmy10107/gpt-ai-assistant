-- Overlap：信一排進 outbox 就立刻叫 overlap-tick 寄出（不用等每 5 分鐘的排程）。
-- 只在這次 INSERT 真的新增了列時呼叫一次；呼叫時帶 {"only":"flush"}，函式只寄信、不跑工作流，所以不會遞迴。
alter table public.outbox drop constraint if exists outbox_status_check;
alter table public.outbox add constraint outbox_status_check check (status in ('queued','sending','sent','failed'));

create or replace function public.overlap_kick() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from new_rows where status = 'queued') then
    perform net.http_post(
      url := 'https://oikecalsogotyqtbivhw.supabase.co/functions/v1/overlap-tick',
      headers := jsonb_build_object('Content-Type', 'application/json',
        'x-tick-secret', (select decrypted_secret from vault.decrypted_secrets where name = 'overlap_tick_secret')),
      body := '{"only":"flush"}'::jsonb, timeout_milliseconds := 60000);
  end if;
  return null;
end $$;
revoke all on function public.overlap_kick() from public, anon, authenticated;

drop trigger if exists overlap_outbox_kick on public.outbox;
create trigger overlap_outbox_kick after insert on public.outbox
  referencing new table as new_rows for each statement execute function public.overlap_kick();
