-- Overlap：通知、信箱綁定、邀請追蹤與自動化設定
-- 請在 schema.sql 之後執行。

alter table public.polls add column if not exists automation jsonb not null default
  '{"nudge":{"on":true,"after_h":24,"max":3},"propose":{"on":true},"autoconfirm":{"on":false,"min_pct":100},"confirmed_mail":{"on":true},"remind":{"on":true},"followup":{"on":false}}'::jsonb;

alter table public.polls add column if not exists host_email text check (host_email is null or char_length(host_email) <= 120);

create table if not exists public.invites (
  poll_id      text not null references public.polls(id) on delete cascade,
  email        text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' and char_length(email) <= 120),
  name         text not null default '' check (char_length(name) <= 40),
  token_hash   text not null,
  status       text not null default 'invited' check (status in ('invited','responded')),
  pid          text,
  nudge_count  int  not null default 0,
  invited_at   timestamptz not null default now(),
  last_sent_at timestamptz,
  responded_at timestamptz,
  primary key (poll_id, email)
);

create table if not exists public.subscribers (
  poll_id      text not null references public.polls(id) on delete cascade,
  pid          text not null,
  email        text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' and char_length(email) <= 120),
  secret_hash  text not null,
  verified     boolean not null default false,
  verify_hash  text not null,
  prefs        jsonb not null default '{"confirmed":true,"remind":true,"changes":false}'::jsonb,
  created_at   timestamptz not null default now(),
  primary key (poll_id, pid)
);

create table if not exists public.outbox (
  id          uuid primary key default gen_random_uuid(),
  poll_id     text not null references public.polls(id) on delete cascade,
  kind        text not null,
  to_email    text not null,
  to_name     text not null default '',
  payload     jsonb not null default '{}'::jsonb,
  dedupe_key  text not null unique,
  status      text not null default 'queued' check (status in ('queued','sent','failed')),
  error       text,
  created_at  timestamptz not null default now(),
  sent_at     timestamptz
);
create index if not exists outbox_queued_idx on public.outbox(status, created_at) where status = 'queued';

alter table public.invites enable row level security;
alter table public.subscribers enable row level security;
alter table public.outbox enable row level security;
-- 同樣不建立 policy：只有 service role（Edge Function）與下面的函式能存取。

-- 1) get_poll 多回傳自動化設定
create or replace function public.get_poll(p_id text) returns json
language sql security definer stable set search_path = '' as $$
  select json_build_object(
    'poll', json_build_object(
      'id', p.id, 'title', p.title, 'start', p.start_date, 'days', p.days,
      'from', p.from_hour, 'to', p.to_hour, 'tz', p.tz, 'expected', p.expected,
      'deadline', p.deadline, 'confirmed', p.confirmed, 'created', p.created_at,
      'automation', p.automation),
    'responses', coalesce((
      select json_agg(json_build_object('pid', r.pid, 'name', r.name, 'g', r.g, 'updated', r.updated_at)
                      order by r.updated_at)
      from public.responses r where r.poll_id = p.id), '[]'::json))
  from public.polls p where p.id = p_id
$$;

-- 2) upsert_response 多一個選填的邀請權杖：填寫後把邀請標為「已回覆」
drop function if exists public.upsert_response(text,text,text,text,text);
create or replace function public.upsert_response(
  p_poll text, p_pid text, p_secret text, p_name text, p_g text, p_invite text default null
) returns void
language plpgsql security definer set search_path = '' as $$
declare
  v_poll public.polls%rowtype;
  v_len int;
  v_existing text;
begin
  select * into v_poll from public.polls where id = p_poll;
  if not found then raise exception 'poll not found'; end if;
  v_len := v_poll.days * (v_poll.to_hour - v_poll.from_hour) * 2;
  if char_length(p_g) <> v_len or p_g !~ '^[012]+$' then raise exception 'bad grid'; end if;
  if char_length(coalesce(p_secret, '')) < 16 then raise exception 'secret too short'; end if;
  select secret_hash into v_existing from public.responses where poll_id = p_poll and pid = p_pid;
  if found then
    if v_existing <> public._h(p_secret) then raise exception 'not your response'; end if;
    update public.responses set name = btrim(p_name), g = p_g, updated_at = now()
      where poll_id = p_poll and pid = p_pid;
  else
    if (select count(*) from public.responses where poll_id = p_poll) >= 500 then raise exception 'poll is full'; end if;
    insert into public.responses(poll_id, pid, secret_hash, name, g)
      values (p_poll, p_pid, public._h(p_secret), btrim(p_name), p_g);
  end if;
  if p_invite is not null and p_g ~ '[12]' then
    update public.invites set status = 'responded', pid = p_pid, responded_at = coalesce(responded_at, now())
     where poll_id = p_poll and token_hash = public._h(p_invite);
  end if;
end $$;
revoke all on function public.upsert_response(text,text,text,text,text,text) from public;
grant execute on function public.upsert_response(text,text,text,text,text,text) to anon, authenticated;

-- 3) 主辦人：自動化設定
create or replace function public.set_automation(p_id text, p_host_key text, p_settings jsonb, p_host_email text default null) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if jsonb_typeof(p_settings) <> 'object' or char_length(p_settings::text) > 2000 then raise exception 'bad settings'; end if;
  if p_host_email is not null and p_host_email <> '' and p_host_email !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'bad email'; end if;
  update public.polls set automation = p_settings,
         host_email = case when p_host_email is null then host_email else nullif(lower(btrim(p_host_email)), '') end
   where id = p_id and host_hash = public._h(p_host_key);
  if not found then raise exception 'not the host'; end if;
end $$;

-- 4) 主辦人：加入邀請名單並排入邀請信。p_invites 例：[{"email":"a@x.com","name":"小明"}]
create or replace function public.add_invites(p_id text, p_host_key text, p_invites jsonb) returns int
language plpgsql security definer set search_path = '' as $$
declare
  i jsonb; v_tok text; v_n int := 0; v_email text;
begin
  if not exists (select 1 from public.polls where id = p_id and host_hash = public._h(p_host_key)) then
    raise exception 'not the host';
  end if;
  if jsonb_typeof(p_invites) <> 'array' or jsonb_array_length(p_invites) > 100 then raise exception 'too many invites'; end if;
  if (select count(*) from public.invites where poll_id = p_id) + jsonb_array_length(p_invites) > 200 then
    raise exception 'invite limit reached';
  end if;
  for i in select * from jsonb_array_elements(p_invites) loop
    v_email := lower(btrim(i->>'email'));
    if v_email !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then continue; end if;
    if exists (select 1 from public.invites where poll_id = p_id and email = v_email) then continue; end if;
    v_tok := encode(extensions.gen_random_bytes(12), 'hex');
    insert into public.invites(poll_id, email, name, token_hash)
      values (p_id, v_email, left(coalesce(i->>'name', ''), 40), public._h(v_tok));
    insert into public.outbox(poll_id, kind, to_email, to_name, payload, dedupe_key)
      values (p_id, 'invite', v_email, left(coalesce(i->>'name', ''), 40), jsonb_build_object('token', v_tok),
              'invite:' || p_id || ':' || v_email);
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- 5) 主辦人：立即催促尚未填寫的人（排入佇列，由 tick 寄出）
create or replace function public.nudge_now(p_id text, p_host_key text) returns int
language plpgsql security definer set search_path = '' as $$
declare r record; v_tok text; v_n int := 0;
begin
  if not exists (select 1 from public.polls where id = p_id and host_hash = public._h(p_host_key)) then
    raise exception 'not the host';
  end if;
  for r in select * from public.invites where poll_id = p_id and status = 'invited'
           and (last_sent_at is null or last_sent_at < now() - interval '1 hour') loop
    -- 催促信需要新的連結權杖，舊權杖只存雜湊，所以重新發一組
    v_tok := encode(extensions.gen_random_bytes(12), 'hex');
    update public.invites set token_hash = public._h(v_tok), last_sent_at = now(), nudge_count = nudge_count + 1
      where poll_id = p_id and email = r.email;
    insert into public.outbox(poll_id, kind, to_email, to_name, payload, dedupe_key)
      values (p_id, 'nudge', r.email, r.name, jsonb_build_object('token', v_tok, 'manual', true),
              'nudge-manual:' || p_id || ':' || r.email || ':' || extract(epoch from now())::bigint);
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- 6) 主辦人：看邀請追蹤與寄信紀錄
create or replace function public.host_view(p_id text, p_host_key text) returns json
language plpgsql security definer stable set search_path = '' as $$
begin
  if not exists (select 1 from public.polls where id = p_id and host_hash = public._h(p_host_key)) then
    raise exception 'not the host';
  end if;
  return json_build_object(
    'invites', coalesce((select json_agg(json_build_object('email', email, 'name', name, 'status', status,
        'nudges', nudge_count, 'invited', invited_at, 'last_sent', last_sent_at) order by invited_at)
      from public.invites where poll_id = p_id), '[]'::json),
    'host_email', (select host_email from public.polls where id = p_id),
    'subscribers', (select count(*) from public.subscribers where poll_id = p_id and verified),
    'log', coalesce((select json_agg(x) from (
        select kind, to_email as "to", status, created_at as at from public.outbox
        where poll_id = p_id order by created_at desc limit 50) x), '[]'::json));
end $$;

-- 7) 任何參與者：綁定自己的信箱（會寄驗證信）
create or replace function public.subscribe(p_poll text, p_pid text, p_secret text, p_email text, p_prefs jsonb)
returns void
language plpgsql security definer set search_path = '' as $$
declare v_tok text; v_email text := lower(btrim(p_email));
begin
  if not exists (select 1 from public.polls where id = p_poll) then raise exception 'poll not found'; end if;
  if v_email !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'bad email'; end if;
  if char_length(coalesce(p_secret, '')) < 16 then raise exception 'secret too short'; end if;
  if exists (select 1 from public.subscribers where poll_id = p_poll and pid = p_pid and secret_hash <> public._h(p_secret)) then
    raise exception 'not your subscription';
  end if;
  if (select count(*) from public.subscribers where poll_id = p_poll) >= 500 then raise exception 'too many subscribers'; end if;
  -- 防止連按重寄：同一人每 60 秒最多一封驗證信
  if exists (select 1 from public.outbox where poll_id = p_poll and kind = 'verify'
             and dedupe_key like 'verify:' || p_poll || ':' || p_pid || ':%' and created_at > now() - interval '60 seconds') then
    raise exception '剛寄過，請等 1 分鐘再試';
  end if;
  v_tok := encode(extensions.gen_random_bytes(16), 'hex');
  insert into public.subscribers(poll_id, pid, email, secret_hash, verified, verify_hash, prefs)
    values (p_poll, p_pid, v_email, public._h(p_secret), false, public._h(v_tok), coalesce(p_prefs, '{"confirmed":true,"remind":true,"changes":false}'::jsonb))
  on conflict (poll_id, pid) do update
    set email = excluded.email, verified = false, verify_hash = excluded.verify_hash, prefs = excluded.prefs;
  insert into public.outbox(poll_id, kind, to_email, payload, dedupe_key)
    values (p_poll, 'verify', v_email, jsonb_build_object('token', v_tok),
            'verify:' || p_poll || ':' || p_pid || ':' || extract(epoch from now())::bigint);
end $$;

create or replace function public.verify_subscription(p_token text) returns text
language plpgsql security definer set search_path = '' as $$
declare v_poll text;
begin
  update public.subscribers set verified = true where verify_hash = public._h(p_token) returning poll_id into v_poll;
  if v_poll is null then raise exception 'invalid or expired link'; end if;
  return v_poll;
end $$;

create or replace function public.my_subscription(p_poll text, p_pid text, p_secret text) returns json
language sql security definer stable set search_path = '' as $$
  select json_build_object(
    'email', regexp_replace(s.email, '^(.).*(@.*)$', '\1***\2'),
    'verified', s.verified, 'prefs', s.prefs)
  from public.subscribers s
  where s.poll_id = p_poll and s.pid = p_pid and s.secret_hash = public._h(p_secret)
$$;

create or replace function public.unsubscribe(p_poll text, p_pid text, p_secret text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.subscribers where poll_id = p_poll and pid = p_pid and secret_hash = public._h(p_secret);
end $$;

do $$
declare f text;
begin
  foreach f in array array[
    'set_automation(text,text,jsonb,text)','add_invites(text,text,jsonb)','nudge_now(text,text)','host_view(text,text)',
    'subscribe(text,text,text,text,jsonb)','verify_subscription(text)','my_subscription(text,text,text)','unsubscribe(text,text,text)'
  ] loop
    execute format('revoke all on function public.%s from public', f);
    execute format('grant execute on function public.%s to anon, authenticated', f);
  end loop;
end $$;
