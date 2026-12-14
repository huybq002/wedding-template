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

-- ===== Cài đặt nhạc nền (admin.html) =====
create table if not exists public.settings (
  key   text primary key,
  value jsonb not null
);
alter table public.settings enable row level security;
drop policy if exists "settings_select" on public.settings;
drop policy if exists "settings_write"  on public.settings;
-- Khách đọc được cài đặt; chỉ tài khoản admin (đã đăng nhập) mới được ghi
create policy "settings_select" on public.settings for select to anon, authenticated using (true);
create policy "settings_write"  on public.settings for all to authenticated using (true) with check (true);

-- Kho file nhạc (public, tối đa 10MB, chỉ nhận audio)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('music', 'music', true, 10485760, array['audio/mpeg','audio/mp3','audio/mp4','audio/x-m4a','audio/aac','audio/ogg','audio/wav','audio/x-wav'])
on conflict (id) do update set public = true, file_size_limit = 10485760;
drop policy if exists "music_admin_write" on storage.objects;
create policy "music_admin_write" on storage.objects for all to authenticated
  using (bucket_id = 'music') with check (bucket_id = 'music');

-- ===== Duyệt lời chúc trong admin.html =====
-- Admin (đã đăng nhập) xem được cả lời chúc đã ẩn, ẩn/hiện (cột hidden) và xoá
drop policy if exists "wishes_admin" on public.wishes;
create policy "wishes_admin" on public.wishes for all to authenticated using (true) with check (true);
