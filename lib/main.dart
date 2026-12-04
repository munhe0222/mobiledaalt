// ХоолГо - Дархан хотын хоол захиалгын апп
// Бие даалтын ажил. Гүйцэтгэсэн: Г.Мөнх-Эрдэнэ (B242270124)

import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Хадгалсан бүртгэл, хаягийг ачаална
  await app.load();
  runApp(const HoolGoApp());
}

class HoolGoApp extends StatelessWidget {
  const HoolGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ХоолГо',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Гар утасны апп: компьютер/таблет дээр нээхэд утасны өргөнтэй (430px) харагдана
      builder: (context, child) {
        final width = MediaQuery.sizeOf(context).width;
        if (width <= 500) return child!;
        return ColoredBox(
          color: const Color(0xFFEDE7E1),
          child: Center(
            child: Container(
              width: 430,
              margin: const EdgeInsets.symmetric(vertical: 16),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 10))],
              ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(size: Size(430, MediaQuery.sizeOf(context).height - 32)),
                child: child!,
              ),
            ),
          ),
        );
      },
      // Өмнө нэвтэрсэн бол шууд нүүр рүү орно
      home: app.currentUser == null ? const SplashScreen() : const MainScreen(),
    );
  }
}
