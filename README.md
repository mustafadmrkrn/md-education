# MD Education (deneme sürümü)

Eğitim platformu: ders vitrini ve admin, kurum, öğretmen, öğrenci, veli panelleri.

- Arayüz tek dosyadır (`index.html`), GitHub Pages ile yayınlanır.
- Veriler ve girişler Supabase'de tutulur (Frankfurt). Her rol yalnızca yetkili olduğu veriyi görür; kurallar `supabase/` klasöründedir.
- Giriş sayfasındaki "Örnek veriyle gezin" bölümü şifresizdir ve hiçbir şey kaydetmez.
- Dosya ve video yükleme henüz yoktur; bağlantı (https://) kullanılır.

**Not:** Dersler ve ücretler örnektir. Aydınlatma ve açık rıza metinleri taslaktır. Hukuki onay tamamlanmadan gerçek öğrenci veya veli bilgisi girmeyin.

## Kod atölyesi (Lise)
Lise kodlama öğrencileri için oyunlu Python görevleri (10 seviye). Python motoru (Pyodide 314.0.8) `pyodide/` klasöründen çalışır, dışarıdan dosya yüklenmez. İlerleme `kod_ilerleme` tablosuna (`supabase/003_kod_atolyesi.sql`) kaydedilir.
