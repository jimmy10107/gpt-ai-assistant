-- Overlap：免註冊排時間投票 — Supabase 資料庫結構
-- 設計：資料表開啟 RLS 且不建立任何 policy，匿名使用者無法直接讀寫資料表。
-- 所有存取都走下面的 SECURITY DEFINER 函式，並用「不可猜的 poll id」與「密鑰」驗證。

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.polls (
  id          text primary key check (id ~ '^[a-z0-9]{8,32}$'),
  host_hash   text not null,
  title       text not null check (char_length(title) between 1 and 80),
  start_date  date not null,
  days        int  not null check (days between 1 and 14),
  from_hour   int  not null check (from_hour between 0 and 23),
  to_hour     int  not null check (to_hour between 1 and 24),
  tz          text not null check (char_length(tz) <= 64),
  expected    int  not null default 0 check (expected between 0 and 500),
  deadline    text not null default '' check (char_length(deadline) <= 32),
  confirmed   jsonb,
  created_at  timestamptz not null default now(),
  check (to_hour > from_hour)
);

create table if not exists public.responses (
  poll_id      text not null references public.polls(id) on delete cascade,
  pid          text not null check (pid ~ '^[a-z0-9]{8,32}$'),
  secret_hash  text not null,
  name         text not null check (char_length(name) between 1 and 40),
  g            text not null,
  updated_at   timestamptz not null default now(),
  primary key (poll_id, pid)
);

alter table public.polls enable row level security;
alter table public.responses enable row level security;
-- 刻意不建立任何 policy：anon / authenticated 無法直接存取資料表。

create or replace function public._h(s text) returns text
language sql immutable set search_path = '' as $$
  select encode(extensions.digest(convert_to(s, 'UTF8'), 'sha256'), 'hex')
$$;

create or replace function public.create_poll(
  p_id text, p_host_key text, p_title text, p_start date, p_days int,
  p_from int, p_to int, p_tz text, p_expected int, p_deadline text
) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if char_length(coalesce(p_host_key, '')) < 16 then
    raise exception 'host key too short';
  end if;
  insert into public.polls(id, host_hash, title, start_date, days, from_hour, to_hour, tz, expected, deadline)
  values (p_id, public._h(p_host_key), btrim(p_title), p_start, p_days, p_from, p_to, p_tz,
          coalesce(p_expected, 0), coalesce(p_deadline, ''));
end $$;

create or replace function public.get_poll(p_id text) returns json
language sql security definer stable set search_path = '' as $$
  select json_build_object(
    'poll', json_build_object(
      'id', p.id, 'title', p.title, 'start', p.start_date, 'days', p.days,
      'from', p.from_hour, 'to', p.to_hour, 'tz', p.tz, 'expected', p.expected,
      'deadline', p.deadline, 'confirmed', p.confirmed, 'created', p.created_at),
    'responses', coalesce((
      select json_agg(json_build_object('pid', r.pid, 'name', r.name, 'g', r.g, 'updated', r.updated_at)
                      order by r.updated_at)
      from public.responses r where r.poll_id = p.id), '[]'::json))
  from public.polls p where p.id = p_id
$$;

create or replace function public.upsert_response(
  p_poll text, p_pid text, p_secret text, p_name text, p_g text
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
    if (select count(*) from public.responses where poll_id = p_poll) >= 500 then
      raise exception 'poll is full';
    end if;
    insert into public.responses(poll_id, pid, secret_hash, name, g)
      values (p_poll, p_pid, public._h(p_secret), btrim(p_name), p_g);
  end if;
end $$;

create or replace function public.confirm_poll(p_id text, p_host_key text, p_d int, p_s int, p_len int)
returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.polls
     set confirmed = json_build_object('d', p_d, 's', p_s, 'len', p_len, 'at', extract(epoch from now()) * 1000)::jsonb
   where id = p_id and host_hash = public._h(p_host_key);
  if not found then raise exception 'not the host'; end if;
end $$;

create or replace function public.unconfirm_poll(p_id text, p_host_key text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  update public.polls set confirmed = null where id = p_id and host_hash = public._h(p_host_key);
  if not found then raise exception 'not the host'; end if;
end $$;

create or replace function public.delete_poll(p_id text, p_host_key text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.polls where id = p_id and host_hash = public._h(p_host_key);
  if not found then raise exception 'not the host'; end if;
end $$;

-- 只開放這些函式給匿名使用者
revoke all on function public._h(text) from public, anon, authenticated;
revoke all on function public.create_poll(text,text,text,date,int,int,int,text,int,text) from public;
revoke all on function public.get_poll(text) from public;
revoke all on function public.upsert_response(text,text,text,text,text) from public;
revoke all on function public.confirm_poll(text,text,int,int,int) from public;
revoke all on function public.unconfirm_poll(text,text) from public;
revoke all on function public.delete_poll(text,text) from public;

grant execute on function public.create_poll(text,text,text,date,int,int,int,text,int,text) to anon, authenticated;
grant execute on function public.get_poll(text) to anon, authenticated;
grant execute on function public.upsert_response(text,text,text,text,text) to anon, authenticated;
grant execute on function public.confirm_poll(text,text,int,int,int) to anon, authenticated;
grant execute on function public.unconfirm_poll(text,text) to anon, authenticated;
grant execute on function public.delete_poll(text,text) to anon, authenticated;
