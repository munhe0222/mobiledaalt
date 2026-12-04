# ХоолГо – Дархан хотын хоол захиалгын апп (Flutter)

Бие даалтын ажил · Гүйцэтгэсэн: Г.Мөнх-Эрдэнэ (B242270124)

## 📱 Утсаараа турших (вэб хувилбар)

Доорх QR кодыг утасны камераар уншуулбал аппын вэб хувилбар нээгдэнэ:

<img src="qr_web.png" width="220" alt="ХоолГо вэб хувилбарын QR">

Холбоос: **https://munhe0222.github.io/mobile/**

Туршилтын бүртгэл: **99112233 / 123456**

## Гол боломжууд

- Бүртгүүлэх / нэвтрэх (нэг утас, имэйлээр нэг л удаа бүртгүүлнэ), үйлчилгээний нөхцөл
- 32 хоол, 4 ангилал, хайлт, таалагдсан, сагс
- Хүргэх хаяг: GPS + газрын зураг, Google Maps-аар шалгах; Дархан сумын хаана ч хүргэлт 3,000₮
- Төлбөр: бэлэн, карт, QPay / SocialPay QR код
- Захиалга хянах: 4 шат, үлдсэн хугацаа, газрын зураг дээр хүргэгч хөдөлнө
- Бүх өгөгдөл (бүртгэл, сагс, захиалга) төхөөрөмж дээр хадгалагдана

## Вэб хувилбарыг шинэчлэх

```
deploy_web.bat
```
(вэб хувилбарыг бүтээж, `gh-pages` салбар руу оруулна)

## VS Code дээр ажиллуулах

1. Zip-ийг задлаад `hoolgo` хавтсыг **VS Code → File → Open Folder**-оор нээнэ.
2. **Эхний удаа л** VS Code-ийн Terminal (Ctrl + `) дээр:
   ```
   flutter create --project-name hoolgo --org mn.hoolgo --platforms=android,web,windows .
   flutter pub get
   ```
   (эсвэл `ehluuleh.bat` файлыг давхар товшино)
   `flutter create .` нь зөвхөн дутуу android/web/windows хавтсуудыг үүсгэнэ, `lib/` кодыг өөрчлөхгүй.
3. Ажиллуулах:
   - Chrome дээр: `flutter run -d chrome`
   - Android утас/эмулятор дээр: төхөөрөмжөө сонгоод **F5** эсвэл `flutter run`

Туршилтын бүртгэл: **99112233 / 123456** (эсвэл шинээр бүртгүүлнэ)

## Хавтасны бүтэц

```
lib/
├── main.dart                     – апп эхлэх цэг
├── theme/app_theme.dart          – өнгө, загвар
├── models/                       – өгөгдлийн загварууд
│   ├── food.dart                 – хоол, ангилал
│   ├── user.dart                 – хэрэглэгч
│   ├── cart_item.dart            – сагсны мөр
│   ├── order.dart                – захиалга, төлөв
│   └── delivery_address.dart     – хүргэх хаяг
├── data/foods.dart               – 32 хоол (бодит цэс, үнэ)
├── state/app_state.dart          – аппын төлөв (ChangeNotifier)
├── services/location_service.dart – GPS, хаяг олох, хүргэлтийн үнэ
├── utils/format.dart             – ₮ формат, огноо
├── widgets/                      – дахин ашиглагддаг widget-ууд
│   ├── common.dart               – гарчиг, тоо ширхэг, хоосон дэлгэц
│   ├── food_card.dart            – хоолны карт, мөр
│   └── food_image.dart           – хоолны зураг
└── screens/                      – дэлгэц бүр тусдаа файл
    ├── splash_screen.dart        – 1. Эхлэл
    ├── login_screen.dart         – 2. Нэвтрэх
    ├── register_screen.dart      – 3. Бүртгүүлэх
    ├── main_screen.dart          – 4. Доод цэстэй үндсэн дэлгэц
    ├── home_screen.dart          – 5. Нүүр (ангиллаар солигддог)
    ├── food_detail_screen.dart   – 6. Хоолны дэлгэрэнгүй, орц
    ├── search_screen.dart        – 7. Хайлт
    ├── favorites_screen.dart     – 8. Таалагдсан / Өмнө захиалсан
    ├── cart_screen.dart          – 9. Сагс
    ├── checkout_screen.dart      – 10. Захиалга баталгаажуулах
    ├── address_screen.dart       – 11. Хүргэх хаяг (газрын зураг + GPS)
    ├── order_success_screen.dart – 12. Захиалга амжилттай
    ├── profile_screen.dart       – 13. Профайл
    ├── order_history_screen.dart – 14. Захиалгын түүх
    ├── edit_profile_screen.dart  – 15. Мэдээлэл засах
    └── order_tracking_screen.dart – 16. Захиалга хянах
assets/images/                    – 32 хоолны бодит зураг
```

## Ашигласан сангууд

| Сан | Үүрэг |
|---|---|
| geolocator | Утасны GPS байршил |
| flutter_map, latlong2 | Газрын зураг (Esri / OpenStreetMap) |
| http | Координатаас хаяг олох |

## Анхаарах

- Газрын зураг, хаяг олох нь интернэт шаардана. Хоолны зураг апп дотроо байгаа.
- Байршлын зөвшөөрлийг `android/app/src/main/AndroidManifest.xml`-д аль хэдийн нэмсэн.
- Хүргэлт зөвхөн Дархан сумын нутаг дэвсгэрт (хил нь ойролцоогоор).
- Өгөгдөл санах ойд хадгалагдана (апп хаахад бүртгэл, захиалга арилна).
