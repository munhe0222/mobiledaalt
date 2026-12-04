// ХоолГо аппын лого: хоол хүргэгч скүүтэртэй улбар шар дүрс + "ХоолГо" бичиг.
// Нүүр, эхлэл, нэвтрэх дэлгэц болон "Аппын тухай" хэсэгт ашиглана.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Зөвхөн дүрс тэмдэг: хоол хүргэгч скүүтэртэй лого (assets/images/logo.png)
class LogoMark extends StatelessWidget {
  final double size;

  const LogoMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(color: const Color(0x40D94E12), blurRadius: size * 0.25, offset: Offset(0, size * 0.08)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset('assets/images/logo.png', width: size, height: size, fit: BoxFit.cover),
      ),
    );
  }
}

// Дүрс тэмдэг + "ХоолГо" бичиг
class HoolGoLogo extends StatelessWidget {
  final double size;
  final bool onDark; // бараан дэвсгэр дээр бол цагаан бичигтэй
  final bool showSlogan;

  const HoolGoLogo({super.key, this.size = 36, this.onDark = false, this.showSlogan = false});

  @override
  Widget build(BuildContext context) {
    final textColor = onDark ? Colors.white : AppColors.text;
    final goColor = onDark ? const Color(0xFFFFB27A) : AppColors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoMark(size: size),
        SizedBox(width: size * 0.28),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(children: [
                TextSpan(text: 'Хоол', style: TextStyle(color: textColor)),
                TextSpan(text: 'Го', style: TextStyle(color: goColor)),
              ]),
              style: TextStyle(fontSize: size * 0.62, fontWeight: FontWeight.w900, height: 1.05, letterSpacing: -0.5),
            ),
            if (showSlogan)
              Text(
                'Дарханы амттай хоол',
                style: TextStyle(fontSize: size * 0.26, color: onDark ? Colors.white70 : AppColors.grey),
              ),
          ],
        ),
      ],
    );
  }
}
