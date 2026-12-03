# Sınıf Yılbaşı Çekilişi

Bu proje Netlify Functions + Supabase kullanır. Veritabanı erişimi yalnızca sunucu fonksiyonundadır; Supabase service-role anahtarı tarayıcıya gönderilmez.

## 1. Supabase kurulumu
1. Supabase'de yeni proje oluştur.
2. SQL Editor bölümünde `database.sql` dosyasının tamamını çalıştır.
3. Project Settings > API bölümünden Project URL ve `service_role` anahtarını al. Bu anahtarı kimseyle paylaşma.

## 2. Yönetici şifresi
Yönetici parolasını düz metin olarak HTML'e koyma. Yerel bilgisayarında Node.js kurulu iken proje klasöründe çalıştır:
```bash
npm install
node -e "const b=require('bcryptjs'); console.log(b.hashSync('BURAYA_YENI_GUCLU_SIFRE',12))"
```
Çıkan bcrypt değerini Netlify ortam değişkeni `ADMIN_PASSWORD_HASH` olarak ekle.
Daha önce sohbet içinde paylaşılan parolayı yayın ortamında kullanma.

## 3. Netlify ortam değişkenleri
Netlify > Site configuration > Environment variables:
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`
- `JWT_SECRET` (en az 32 karakter rastgele gizli değer)
- `ADMIN_PASSWORD_HASH`

Değişkenleri ekledikten sonra yeniden deploy et.

## 4. Yayınlama
1. Bu klasörü GitHub deposuna yükle.
2. Netlify'da Add new site > Import an existing project ile depoyu bağla.
3. Build command boş bırakılabilir; publish directory `public`.
4. Deploy et.

Yerelde:
```bash
npm install
npm run dev
```

## Önemli kapsam ve geliştirme notları
- Kayıt adı veritabanında benzersizdir; ilk kayıt ismi rezerve eder.
- Katılımcı oturumu aynı tarayıcıda 12 saatlik imzalı token ile sürer; başka cihazda PIN gerekir.
- PIN'ler bcrypt ile hashlenir.
- Tercihler kayıt sonrasında ve çekiliş açıklanmadan önce değiştirilebilir; yayınlandıktan sonra katılımcı endpoint'i kilitlenir.
- Yönetici toplu yeni kura, yayınlama, iptal, PIN sıfırlama, tercih listesi sınırını değiştirme ve tekli eşleşme değişikliği yapabilir.
- Tekli eşleşme değişikliğinde tüm dağılım yeniden hesaplanır; yasaklı eşleşmeler korunur.
- Önceki kura `draws` ve `assignments` tablolarında tutulur.
- Yönetici panelinde tercih listeleri görüntülenir. Yönetici tercih değiştirme ve isim değiştirme işlemleri için API uçları mevcut olsa da henüz panelde düzenleme arayüzü yoktur.
- İsimler `api.mjs` içindeki `names` dizisinde sabittir.
- Bu MVP'de gelişmiş hız sınırlama, e-posta/telefon kurtarma ve çok faktörlü yönetici girişi yoktur. Gerçek sınıf kullanımından önce güvenlik testi yapılmalıdır.
