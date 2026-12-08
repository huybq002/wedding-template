-- Chạy trong Supabase Dashboard > SQL Editor
create extension if not exists unaccent with schema extensions;

create table if not exists public.wishes (
  id         bigint generated always as identity primary key,
  name       text not null check (char_length(btrim(name))    between 1 and 40),
  message    text not null check (char_length(btrim(message)) between 1 and 500),
  hidden     boolean not null default false,   -- đặt true trong Table Editor để ẩn lời chúc
  created_at timestamptz not null default now()
);
-- (nếu đã tạo bảng từ bản trước) alter table public.wishes add column if not exists hidden boolean not null default false;

-- Chặn nội dung không phù hợp ở phía server (không thể bypass bằng cách sửa JS)
create or replace function public.wishes_moderate() returns trigger
language plpgsql set search_path = public, extensions as $$
declare
  t   text := lower(new.name || ' ' || new.message);
  n   text := regexp_replace(unaccent(lower(new.name || ' ' || new.message)), '[^a-z0-9 ]', '', 'g');
  bad_d text := '(^|[^[:alnum:]])(lồn|địt|đụ|đéo|cặc|buồi|đĩ|đù|chó đẻ|mẹ mày|thằng chó|con chó|óc chó|đồ ngu|khốn nạn|mất dạy|súc vật|cút đi|chết đi)($|[^[:alnum:]])';
  bad_n text := '(^| )(dm|dmm|dcm|dkm|vcl|vkl|clgt|cmm|du ma|dit me|con di|fuck|fck|shit|bitch|asshole|dick|pussy|cunt|slut)( |$)';
begin
  if t ~* '(https?://|www\.|[a-z0-9-]+\.(com|net|org|vn|xyz|top|info|io|me|ly|cc|club)\y)'
     or t ~ '(\+?84|0)[ .-]?[0-9]([ .-]?[0-9]){8,}'
     or t ~ bad_d or n ~ bad_n then
    raise exception 'wish rejected' using errcode = 'P0001';
  end if;
  new.name := btrim(new.name); new.message := btrim(new.message);
  new.hidden := false;
  return new;
end $$;

drop trigger if exists wishes_moderate on public.wishes;
create trigger wishes_moderate before insert on public.wishes
  for each row execute function public.wishes_moderate();

alter table public.wishes enable row level security;
drop policy if exists "wishes_select" on public.wishes;
drop policy if exists "wishes_insert" on public.wishes;
-- Khách chỉ xem lời chúc chưa bị ẩn, và chỉ được thêm mới
create policy "wishes_select" on public.wishes for select to anon using (hidden = false);
create policy "wishes_insert" on public.wishes for insert to anon with check (true);
