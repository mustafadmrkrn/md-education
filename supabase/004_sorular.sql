-- Soru çözümü: soru setleri, öğrenci cevapları, öğretmen değerlendirmesi, PDF deposu
create table public.soru_setleri(id bigint primary key, ogretmen text not null, ders text, hedef text[], data jsonb not null check (pg_column_size(data) < 200000));
create table public.soru_cevaplari(set_id bigint not null references public.soru_setleri(id) on delete cascade, ogrenci text not null, data jsonb not null check (pg_column_size(data) < 60000), primary key(set_id,ogrenci));
create table public.soru_degerlendirme(set_id bigint not null references public.soru_setleri(id) on delete cascade, ogrenci text not null, data jsonb not null check (pg_column_size(data) < 60000), primary key(set_id,ogrenci));

create function ozel.set_sahibi(i bigint) returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.soru_setleri s where s.id=i and ozel.rol()='ogretmen' and s.ogretmen=ozel.ad()) $$;
create function ozel.set_ogrenci(i bigint, a text) returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.soru_setleri s join public.ogrenciler o on o.ad=a
    where s.id=i and s.data->>'durum'='yayinda'
    and ((s.hedef is not null and a=any(s.hedef)) or (s.hedef is null and s.ders is not null and s.ders=any(o.dersler)))) $$;
create function ozel.pdf_gorur(n text) returns boolean language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.soru_setleri s where s.data->'pdf'->>'yol'=n
    and (ozel.yonetici() or (ozel.rol()='ogretmen' and s.ogretmen=ozel.ad())
         or exists(select 1 from ozel.cocuklar() c where ozel.set_ogrenci(s.id,c)))) $$;
grant execute on all functions in schema ozel to authenticated;

do $$ declare t text; begin
  foreach t in array array['soru_setleri','soru_cevaplari','soru_degerlendirme'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('revoke truncate, references, trigger on public.%I from authenticated', t);
  end loop; end $$;

create policy ss_oku on public.soru_setleri for select to authenticated using (
  ozel.yonetici() or (ozel.rol()='ogretmen' and ogretmen=ozel.ad())
  or exists(select 1 from ozel.cocuklar() c where ozel.set_ogrenci(id,c)));
create policy ss_yaz on public.soru_setleri for all to authenticated
  using (ozel.yonetici() or (ozel.rol()='ogretmen' and ogretmen=ozel.ad()))
  with check (ozel.yonetici() or (ozel.rol()='ogretmen' and ogretmen=ozel.ad()
    and (ders is null or ozel.hoca_dersi(ders)) and (ders is not null or hedef is not null)
    and (hedef is null or not exists(select 1 from unnest(hedef) h where not ozel.hoca_ogrencisi(h)))));

create policy sc_oku on public.soru_cevaplari for select to authenticated using (ozel.yonetici() or ozel.set_sahibi(set_id) or ogrenci in (select ozel.cocuklar()));
create policy sc_ekle on public.soru_cevaplari for insert to authenticated with check (ozel.rol()='ogrenci' and ogrenci=ozel.ad() and ozel.set_ogrenci(set_id,ogrenci));
create policy sc_guncelle on public.soru_cevaplari for update to authenticated
  using (ozel.yonetici() or ozel.set_sahibi(set_id) or (ozel.rol()='ogrenci' and ogrenci=ozel.ad()))
  with check (ozel.yonetici() or ozel.set_sahibi(set_id) or (ozel.rol()='ogrenci' and ogrenci=ozel.ad() and ozel.set_ogrenci(set_id,ogrenci)));
create policy sc_sil on public.soru_cevaplari for delete to authenticated using (ozel.yonetici() or ozel.set_sahibi(set_id));

create policy sd_oku on public.soru_degerlendirme for select to authenticated using (ozel.yonetici() or ozel.set_sahibi(set_id) or ogrenci in (select ozel.cocuklar()));
create policy sd_yaz on public.soru_degerlendirme for all to authenticated using (ozel.yonetici() or ozel.set_sahibi(set_id)) with check (ozel.yonetici() or ozel.set_sahibi(set_id));

-- Teslim edilen çözüm öğrenci tarafından değiştirilemez; öğretmen yalnızca durumu (yeniden açma) değiştirebilir
create function ozel.cevap_koru() returns trigger language plpgsql set search_path='' as $$
begin
  if ozel.rol()='ogrenci' and old.data->>'durum'='teslim' then raise exception 'Teslim edilen çözüm değiştirilemez'; end if;
  if ozel.rol()='ogretmen' then new.data := old.data || jsonb_build_object('durum', new.data->'durum'); end if;
  return new;
end $$;
create trigger cevap_koru before update on public.soru_cevaplari for each row execute function ozel.cevap_koru();

-- PDF deposu (gizli; yalnızca yetkili kişiler okur)
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('sorular','sorular',false,15728640,array['application/pdf']) on conflict (id) do nothing;
create policy sorular_oku on storage.objects for select to authenticated using (bucket_id='sorular' and (ozel.pdf_gorur(name) or (storage.foldername(name))[1]=(select auth.uid())::text));
create policy sorular_ekle on storage.objects for insert to authenticated with check (bucket_id='sorular' and ozel.rol() in ('ogretmen','admin','kurum') and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy sorular_sil on storage.objects for delete to authenticated using (bucket_id='sorular' and ozel.rol() in ('ogretmen','admin','kurum') and (storage.foldername(name))[1]=(select auth.uid())::text);
