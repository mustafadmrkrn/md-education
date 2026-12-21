create table public.kod_ilerleme(
  ogrenci text not null,
  seviye int not null check (seviye between 1 and 100),
  data jsonb not null check (pg_column_size(data) < 8000),
  primary key (ogrenci, seviye)
);
alter table public.kod_ilerleme enable row level security;
revoke all on public.kod_ilerleme from anon;
revoke truncate, references, trigger on public.kod_ilerleme from authenticated;

create policy kp_oku on public.kod_ilerleme for select to authenticated
  using (ozel.yonetici() or ogrenci in (select ozel.cocuklar()) or ozel.hoca_ogrencisi(ogrenci));
create policy kp_ekle on public.kod_ilerleme for insert to authenticated
  with check (ozel.rol()='ogrenci' and ogrenci=ozel.ad());
create policy kp_guncelle on public.kod_ilerleme for update to authenticated
  using (ozel.rol()='ogrenci' and ogrenci=ozel.ad())
  with check (ozel.rol()='ogrenci' and ogrenci=ozel.ad());
create policy kp_sil on public.kod_ilerleme for delete to authenticated
  using (ozel.yonetici());
