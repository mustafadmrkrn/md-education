# MD Education (deneme sürümü)

Eğitim platformu: ders vitrini ve admin, kurum, öğretmen, öğrenci, veli panelleri.

- Arayüz tek dosyadır (`index.html`), GitHub Pages ile yayınlanır.
- Veriler ve girişler Supabase'de tutulur (Frankfurt). Her rol yalnızca yetkili olduğu veriyi görür; kurallar `supabase/` klasöründedir.
- Giriş sayfasındaki "Örnek veriyle gezin" bölümü şifresizdir ve hiçbir şey kaydetmez.
- Dosya ve video yükleme henüz yoktur; bağlantı (https://) kullanılır.

**Not:** Dersler ve ücretler örnektir. Aydınlatma ve açık rıza metinleri taslaktır. Hukuki onay tamamlanmadan gerçek öğrenci veya veli bilgisi girmeyin.

## Sorular (soru çözümü ve koçluk)
Öğretmen panelinde ve öğrenci panelinde "Sorular" sekmesi. Öğretmen PDF yükler, çoktan seçmeli, doğru/yanlış, kısa cevap ve açık uçlu sorular ekler, derse ya da seçili öğrencilere (koçluk) atar. Öğrenci PDF'e bakarak çözer, öğretmen sonuçları görür ve puanlar. Tablolar ve PDF deposu: `supabase/004_sorular.sql`. PDF görüntüleyici: `pdfjs/` (pdf.js, Apache-2.0).
