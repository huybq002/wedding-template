-- Chạy trong Supabase Dashboard > SQL Editor
create table if not exists public.wishes (
  id         bigint generated always as identity primary key,
  name       text not null check (char_length(btrim(name))    between 1 and 40),
  message    text not null check (char_length(btrim(message)) between 1 and 500),
  created_at timestamptz not null default now()
);

alter table public.wishes enable row level security;

-- Khách (anon key) chỉ được xem và thêm, không sửa/xoá
create policy "wishes_select" on public.wishes for select to anon using (true);
create policy "wishes_insert" on public.wishes for insert to anon with check (true);
