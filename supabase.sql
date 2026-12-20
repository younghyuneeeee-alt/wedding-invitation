-- Supabase > SQL Editor 에 통째로 붙여넣고 Run 하세요.
create table if not exists public.rsvp_submissions (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  side text,
  name text not null check (char_length(name) between 1 and 20),
  phone text,
  attendance text not null check (attendance in ('참석','불참석')),
  guest_count int not null default 0 check (guest_count between 0 and 10),
  companions text check (char_length(companions) <= 60),
  meal_preference text,
  message text check (char_length(message) <= 500)
);
create table if not exists public.guestbook_messages (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  author text not null check (char_length(author) between 1 and 12),
  content text not null check (char_length(content) between 1 and 200),
  color_index int not null default 0 check (color_index between 0 and 5)
);
alter table public.rsvp_submissions enable row level security;
alter table public.guestbook_messages enable row level security;
-- 참석 여부: 누구나 보낼 수 있지만 읽기는 막아둬요 (이름·인원 정보 보호). 결과는 Supabase 대시보드 Table Editor에서 보세요.
create policy "anyone can insert rsvp" on public.rsvp_submissions for insert to anon, authenticated with check (true);
-- 방명록: 누구나 쓰고 읽을 수 있어요.
create policy "anyone can insert guestbook" on public.guestbook_messages for insert to anon, authenticated with check (true);
create policy "anyone can read guestbook" on public.guestbook_messages for select to anon, authenticated using (true);
-- 실시간 반영
alter publication supabase_realtime add table public.guestbook_messages;
