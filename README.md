# Lao Waste Reports

ແອັບ Flutter ສຳລັບແຈ້ງບັນຫາຂີ້ເຫຍື້ອ/ສິ່ງແວດລ້ອມ ແລະຕິດຕາມຜົນການແກ້ໄຂ. ໂປຣເຈັກໃຊ້ Firebase Authentication ແລະ Cloud Firestore.

ໄດ້ແນວຄວາມຄິດການພັດນາມາຈາກບັນຫາທີ່ເກີດຂຶ້ນກັບຄົນລາວບໍ່ວ່າຈະເປັນໂຕເມືອງນະຄອນຫຼວງເອງຫຼືນອກເມືອງ ຕ່າງແຂວາງກໍເຈີບັນຫາດຽວກັນຄືຂີ້ເຫຍື້ອຖືກຈັດການບໍ່ດີ ຖິ້ມຂີ້ເຫຍື້ອຊະຊາຍແລ້ວບໍ່ມີຄົນເກັບ
ແຕ່ບາງເທື່ອເວລາເຮົາເຫັນຂີ້ເຫຍື້ອກໍຢາກຈະແຈ້ງໜ່ວຍງານໃດຫນື່ງເຂົ້າມາເກັບແຕ່ກໍບໍ່ຮູ້ຈະແຈ້ງໃຜແລະບາງທີແຈ້ງໄປກໍບໍ່ມີຄົນຕອບກັບມາແລະຂີ້ເຫຍື້ອກໍຍັງບໍ່ເປັນແບບເກົ່າ ນ້ອງກໍເລີຍຄິດວ່າຖ້າມີແອັບທີ່ສາມາເແຈ້ງຈຸດທີ່ມີຂີ້ເຫຍື້ອເພື່ອໃຫ້ອົງກອນໃດຫນື່ງເຂົ້າໄປດູແລແລະຄວບຄຸມປະລິມານຂີ້ເຫຍື້ອທີ່ມີຫຼາຍເກີນໄປກໍຈະສາມາດລົດຂີ້ເຫຍື້ອຕາມຫົນທາງໄດ້ຫຼາຍຂຶ້ນ.

## ຄວາມສາມາດຂອງແອັບ

- ສະໝັກບັນຊີດ້ວຍອີເມວ/ລະຫັດຜ່ານ ພ້ອມຊື່, ນາມສະກຸນ ແລະເບີໂທ.
- ເຂົ້າລະບົບ, ອອກຈາກລະບົບ ແລະໄປໜ້າ Home ຫຼັງ Login.
- ສ້າງໂພສແຈ້ງບັນຫາ: ປະເພດ, ສະຖານທີ່, ລາຍລະອຽດ ແລະຮູບພາບ.
- ເລືອກຮູບຈາກກ້ອງ ຫຼື Gallery ແລະບັນທຶກ Base64 ໃນ Firestore.
- ໃຊ້ GPS ເພື່ອບັນທຶກ latitude/longitude.
- ເບິ່ງໂພສທັງໝົດແບບ Real-time ແລະເບິ່ງລາຍລະອຽດໂພສແບບເຕັມ.
- ສະແດງສະຖານະ: ຮັບແຈ້ງ, ກຳລັງດຳເນີນການ, ສຳເລັດ.
- ເພີ່ມຮູບຫຼັກຖານຫຼັງແກ້ໄຂ, ປ່ຽນສະຖານະ, ເພີ່ມຄອມເມັ້ນ ແລະຮູບໃນໂພສ.
- ໜ້າ Account ສະແດງຂໍ້ມູນຜູ້ໃຊ້ ແລະໂພສທີ່ຕົນເອງແຈ້ງ.

## ໂຄງສ້າງໄຟລ໌ສຳຄັນ

| ໄຟລ໌ | ໜ້າທີ່ |
|---|---|
| `lib/main.dart` | ເລີ່ມ Flutter ແລະ Firebase |
| `lib/pages/login_page.dart` | Login/Register ດ້ວຍ Firebase Auth |
| `lib/pages/home_page.dart` | Home, ແຖບນຳທາງ ແລະລາຍການໂພສ |
| `lib/pages/add_report_page.dart` | ຟອມສ້າງໂພສ, ຮູບພາບ ແລະ GPS |
| `lib/pages/report_detail_page.dart` | ລາຍລະອຽດ, ສະຖານະ, ຫຼັກຖານ ແລະຄອມເມັ້ນ |
| `lib/pages/account_page.dart` | ຂໍ້ມູນບັນຊີ ແລະໂພສຂອງຂ້ອຍ |
| `lib/widgets/common.dart` | Logo, SectionTitle, ReportCard, StatusStepper |
| `lib/widgets/firebase_connection.dart` | ກວດສອບການເຊື່ອມ Firebase |
| `firestore.rules` | ກົດຄວາມປອດໄພຂອງ Firestore |

## Firebase data model

- `users/{uid}`: `firstName`, `lastName`, `phone`, `email`, `createdAt`
- `reports/{reportId}`: `uid`, `userName`, `type`, `place`, `description`, `lat`, `lng`, `imageBase64`, `status`, `createdAt`
- `reports/{reportId}/comments/{commentId}`: `uid`, `text`, `imageBase64`, `createdAt`
- ຟິວຫຼັກຖານ: `completionImageBase64`, `completionNote`, `completedAt`

## ວິທີເປີດໃຊ້ງານ

```bash
git clone https://github.com/vanisalardsaakheang-cpu/Lao-Waste-reports.git
cd Lao-Waste-reports
flutter pub get
flutter run
```

ກວດໃຫ້ Firebase project ເປັນ `lwrp-2` ແລະເປີດ Email/Password provider.

## ຄຳສັ່ງ Build

```bash
flutter build web --release
flutter build apk --release
```

Web: `https://lwrp-2.firebaseapp.com`

## Prompt Log

ບັນທຶກ Prompt ແລະຜົນງານຈາກການໃຊ້ AI ຈຳນວນ 4 ລາຍການຢູ່ໃນໄຟລ໌ [PROMPT_LOG.md](PROMPT_LOG.md).

## ຂໍ້ຈຳກັດ

ເນື່ອງຈາກໃຊ້ Firestore ເກັບຮູບເປັນ Base64, ຮູບຕ້ອງມີຂະໜາດນ້ອຍເພື່ອບໍ່ໃຫ້ document ເກີນຂະໜາດຈຳກັດ. Firebase Storage ຕ້ອງໃຊ້ billing plan ຈຶ່ງບໍ່ໄດ້ໃຊ້ໃນ flow ຫຼັກ.
