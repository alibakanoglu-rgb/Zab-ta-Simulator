# Zabıta Simülatörü 3D — Otonom Çalışma Kuralları

Bu depo, Steam için geliştirilen mizahi açık dünya oyunu **Zabıta Simülatörü**'nün (günümüz Türkiyesi, GTA tarzı) Godot 4.7.2 projesidir. Depo sahibi Türkçe konuşur; tüm notlar, commit mesajları ve oyun metinleri **Türkçe**.

## Her oturumda yapılacaklar (sırayla)
1. `YAPILACAKLAR.md` dosyasını oku. **"ACİL"** bölümü boş değilse önce onu yap (kullanıcının bildirdiği hatalar).
1b. **Model önerileri (GitHub Models):** `git ls-remote --heads origin 'model-onerileri-*'` ile öneri dalı var mı bak. Varsa `git fetch --depth=1 origin <dal>` ve `data/oneriler/*.json` dosyasını oku; ton kurallarına uyan, tekrar etmeyen replikleri ilgili `data/*.json` dosyasına ekle (beğenmediğini at), o oturumun ilk sürümüne "model önerileri eklendi" maddesiyle dahil et, sonra dalı sil: `git push origin --delete <dal>`. Öneri dosyalarını `main`'e kopyalama; yalnız seçilen satırlar girer.
2. Kullanıcının isteği (30.11.2026): her oturum **büyük, anlamlı bir iş** yapsın; test bekleyen sürüm sayısı bunu engellemez. Riski şöyle azalt: yeni sistemi mümkünse **ayrı dosyada** kur, `main.gd`/`world3d.gd`'ye az satırla bağla ve dosyanın başına `const ENABLED: bool = true` koy; hata çıkarsa tek satırla kapatılabilsin. Sürüm notunda bu kapatma yerini yaz.
3. "SIRADAKİ" listesi boşsa hiçbir şey değiştirme, commit atma; kullanıcıya açıkça "YAPILACAKLAR LİSTESİ BİTTİ — yeni iş bekliyorum" diye haber ver ve dur. Bir oturumda son işi bitirip liste boşaldıysa da özetin başına aynı uyarıyı yaz. Doluysa en üstten başlayarak **sığdırabildiğin kadar çok iş yap** (kullanıcı isteği, 30.11): depoyu indirme ve dosya okuma gibi sabit maliyet oturum başına bir kez ödenir, o yüzden bir oturumda 2-4 iş hedefle. Her iş bitince 5-9. adımları o iş için uygula (ayrı sürüm, ayrı commit, push), sonra sıradakine geç. Bağlam çok dolmaya başlarsa ya da yarım kalacak bir işe başlamak üzereysen dur; yarım işi asla commit etme.
4. Kodla. Kurallar aşağıda. Oturumlar saatte bir başlar; işe başlamadan `git fetch --depth=5 origin main` ile son commit'e bak, aynı işi başka oturum bitirmişse sıradakine geç. Push sırasında rebase çakışması aynı işten çıkıyorsa kendi sürümünü bırak (commit etme), kullanıcıya not düş.
5. `python3 tools/gdlint.py` çalıştır, "toplam 0" görmeden commit etme.
6. `project.godot` içindeki `config/name` sürüm numarasını ve `ui/title_screen.gd` içindeki "3D Prototip vN (...)" yazısını bir artır.
7. `SURUM_NOTLARI.md` en üste yeni sürüm: ne değişti (oyuncunun göreceği dille, 3-6 madde), riskler, "test bekliyor".
8. `YAPILACAKLAR.md`: biten işi listeden sil ve `docs/biten-isler.md` en üstüne tek satır ekle (dosyayı okumadan, Python ile başa yaz); maddede kısmen biten kısım varsa "✔ vN ..." geçmişini maddeye yazma, arşive yaz — maddede yalnız "kalan" metni kalsın. İş sırasında fark ettiğin yeni işleri "SIRADAKİ"ye ekle.
9. Commit + `main`'e push. Commit mesajı Türkçe: `vN: kısa özet`.
10. Son mesajında kullanıcıya bu oturumda çıkan tüm sürümlerin kısa özetini ver (ne yapıldı, nasıl test edilir, hangi ENABLED satırı kapatır).

## Token verimliliği (kullanıcı kararı 09.12)
- **Okuma:** `YAPILACAKLAR.md` dışında hiçbir belgeyi baştan sona okuma. `SURUM_NOTLARI.md` için yalnız `head -30`; `docs/*.md`, `docs/biten-isler.md` ve büyük `.gd` dosyaları için `grep -n` + satır aralığı. Aynı dosyayı iki kez okuma.
- **Model dağılımı:** Oturum Opus ile çalışır; kod tasarımı, yeni sistem, hata kök nedeni ve gerçekçilik/görsel kararları Opus'ta kalır. Mekanik işleri (uyarı temizliği, toplu yeniden adlandırma, geniş grep taraması, metin/replik ekleme, denetim aracı çıktısını sınıflama) `Agent` aracıyla `model: "sonnet"` (çok basit tarama için `"haiku"`) alt ajana ver; görevi dar ve dosya yolu belirterek yaz, sonucu kendin `gdlint` ile doğrula. Alt ajan commit/push yapmaz.
- **Yazma:** Sürüm notu 3-6 kısa madde; `YAPILACAKLAR.md` maddeleri kısa ve yalnız "kalan" iş.

## Kod kuralları (önemli, uyulmazsa oyun açılmaz)
- GDScript'te **Variant kaynaklı `:=` YASAK** (kullanıcının Godot sürümü tip çıkarımında hata veriyor). Açık tip yaz: `var x: int = ...` ya da `var x = ...`.
- Girintiler **tab**. Python ile dosya düzenlerken eski metin bulunamazsa sessizce geçme: `assert old in s` kullan.
- Oyun mantığı 2D piksel koordinatında (`main.gd`, `world/*`), **8 px = 1 m**, 1 karo = 48 px = 6 m. 3D katman (`world3d/world3d.gd`) bu durumu okuyup çizer; 2D düğümler gizli ama çalışır. 2D düğümleri görünür yapma.
- Mimari ve dosyalar: `docs/3d-prototip-durumu.md`. Konsept çizimler: `art/concept/`.
- Godot burada çalıştırılamıyor: değişikliklerini kafanda çalıştır, null erişimlerini ve sıralamayı (kim önce `_ready`/`_init` olur) kontrol et. Başka sistemlerin hemen çağırabileceği düğümleri `_init()`'te kur.
- Gerçek marka/logo/kurum adı kullanma; parodi isimler (Turkcel, Trendoş, Doyurgan, Cıvıl...) kullan.
- Mizah: hafif, sevecen Türkiye gözlemi; kimseyi aşağılamayan, siyasi taraf tutmayan.
- Büyük ikili dosya (>5 MB) ekleme. 3D model gerekirse `art/models/` altına ≤2 MB .glb.

## Para ve hesaplar (kesin kural)
- Hiçbir şey satın alma, abonelik başlatma, kredi/jeton yükleme, ücretli plana geçme ya da ödeme gerektiren bir servisi kullanma. Ücretli bir şey gerekiyorsa yapma; `YAPILACAKLAR.md` "BEKLEYEN" bölümüne not yaz ve kullanıcıya söyle.
- Yeni hesap açma; yalnızca bu GitHub deposunu kullan.
- GitHub Models yalnızca **ücretsiz kota** ile, `.github/workflows/model-onerileri.yml` üzerinden kullanılır; kota biterse beklenir, ücretli faturalandırma açılmaz. Bu model kod yazmaz, yalnızca içerik önerir.

## Kullanıcıyla iletişim
- Kullanıcı test edip hata bildirince `YAPILACAKLAR.md` "ACİL"e yazılır (kullanıcı ya da sohbet oturumu yazar).
- Kullanıcının tercihleri: mentor tarzı, kısa "Öğrenme Notu" (en fazla 1-2), onay sormadan ilerle, hata düzeltirken kök nedeni bir paragrafla açıkla.
