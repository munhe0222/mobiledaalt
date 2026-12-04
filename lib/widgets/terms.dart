// Үйлчилгээний нөхцөл: бүртгүүлэх үед болон профайлаас уншиж танилцана.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class _Term {
  final String title;
  final String body;

  const _Term(this.title, this.body);
}

const List<_Term> _terms = [
  _Term('1. Ерөнхий',
      'ХоолГо нь Дархан-Уул аймгийн Дархан сумын нутаг дэвсгэрт хоол захиалж, хүргүүлэх үйлчилгээ юм. '
          'Аппад бүртгүүлснээр та энэхүү нөхцөлийг хүлээн зөвшөөрсөнд тооцогдоно.'),
  _Term('2. Бүртгэл',
      'Нэг утасны дугаар болон нэг имэйл хаягаар зөвхөн нэг бүртгэл үүсгэнэ. '
          'Та бүртгэлийн мэдээллээ үнэн зөв оруулах ба нууц үгээ бусдад дамжуулахгүй байх үүрэгтэй.'),
  _Term('3. Захиалга',
      'Захиалгыг баталгаажуулсны дараа ресторан хоолыг бэлтгэж эхэлнэ. '
          'Хоол бэлтгэгдэж эхэлсэн захиалгыг цуцлах боломжгүй. Хоолны үнэ цэсэнд заасан үнээр тооцогдоно.'),
  _Term('4. Хүргэлт',
      'Хүргэлт зөвхөн Дархан сумын нутаг дэвсгэрт хийгдэнэ. Хүргэлтийн төлбөр Дархан сумын '
          'хаана ч хүргэсэн 3,000₮ байна. Хүргэлтийн хугацаа ойролцоогоор 30–60 минут.'),
  _Term('5. Төлбөр',
      'Төлбөрийг бэлнээр, картаар (POS) эсвэл QPay, SocialPay QR кодоор төлнө. '
          'QR кодоор төлсөн тохиолдолд гүйлгээ баталгаажсаны дараа захиалга хүлээн авагдана.'),
  _Term('6. Хаяг, байршил',
      'Хүргэлтийг зөв хийхийн тулд апп таны зөвшөөрлөөр байршлыг (GPS) ашиглана. '
          'Байр, орц, давхар, тоотоо зөв оруулах нь хэрэглэгчийн үүрэг бөгөөд буруу хаягаас үүдэх саатлыг ХоолГо хариуцахгүй.'),
  _Term('7. Хувийн мэдээлэл',
      'Таны нэр, утас, имэйл, хаягийг зөвхөн захиалга хүргэх зорилгоор ашиглах ба гуравдагч этгээдэд дамжуулахгүй.'),
  _Term('8. Буцаалт, гомдол',
      'Хоол захиалгаас зөрүүтэй, гэмтэлтэй ирсэн бол хүлээн авснаас хойш 1 цагийн дотор '
          'холбогдоно уу. Шалгаад солих эсвэл төлбөрийг буцаан олгоно.'),
];

// Нөхцөлийг доороос гарах цонхоор харуулна.
// askAccept == true бол "Зөвшөөрөх" товчтой, дарвал true буцаана.
Future<bool> showTerms(BuildContext context, {bool askAccept = false}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Icon(Icons.description_outlined, color: AppColors.primary),
                SizedBox(width: 8),
                Text('Үйлчилгээний нөхцөл', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                for (final t in _terms) ...[
                  Text(t.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(t.body, style: const TextStyle(height: 1.45, color: Color(0xFF444444))),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: askAccept
                    ? FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Уншиж танилцлаа, зөвшөөрч байна'),
                      )
                    : OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Хаах'),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}
