# Yas Dəftəri

Yasa gələnləri və yazılan pulu qeyd etmək üçün Android tətbiqi. Kağız dəftərin yerinə.

<p>
  <img src="screenshots/1-yaslar.png" width="200" alt="Yaslar">
  <img src="screenshots/2-yas.png" width="200" alt="Yasın səhifəsi">
  <img src="screenshots/3-siyahi.png" width="200" alt="Gələnlərin siyahısı">
  <img src="screenshots/4-axtaris.png" width="200" alt="Ümumi axtarış">
  <img src="screenshots/5-qaranliq.png" width="200" alt="Qaranlıq rejim">
</p>

PDF çıxarışı belə görünür:

<img src="screenshots/6-pdf.png" width="420" alt="PDF çıxarışı">

## Nə edir

- Hər yas üçün ayrı siyahı: kim gəlib, haradan gəlib, nə qədər yazıb
- Yazılan pulun cəmi həmişə yuxarıda görünür
- Üçü, yeddisi və qırxı vəfat tarixindən özü hesablanır, vəfat günü 1-ci gün sayılır
- Ümumi axtarış: adı yazırsan, həmin adamın hansı yaslara gəldiyi görünür. `vuqar` yazsan da Vüqar tapılır
- Ada, kəndə, məbləğə və gəlmə vaxtına görə sıralama
- Siyahını PDF kimi çıxarmaq olur
- İxrac və idxal `.qiyascc` faylı ilə
- Açıq və qaranlıq rejim
- İnternet istəmir, hər şey telefonda qalır

## Yükləmək

APK [Releases](https://github.com/qiyascc/yas-notebook/releases/latest) səhifəsindədir.

- `YasDefteri-1.2-arm64.apk` indiki telefonların çoxu üçün
- `YasDefteri-1.2-armv7.apk` köhnə telefonlar üçün

## Sınamaq

Tətbiqin dolu halda necə göründüyünə baxmaq istəyirsinizsə [example.qiyascc](example.qiyascc) faylını telefona endirin, sonra tətbiqdə Ayarlar > İdxal et ilə açın. İçində 5000 nəfərlik nümunə yas var, cəmi 74 927 ₼. Yuxarıdakı şəkillər də ondandır, gələnlərin adları uydurmadır.

## Özünüz yığmaq istəsəniz

Flutter lazımdır.

```
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

## Lisenziya

MIT. Kim necə istəyir elə istifadə edə bilər.

Qiyas CC
