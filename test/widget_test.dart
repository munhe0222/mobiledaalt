// Энгийн шалгалт: апп асахад эхлэлийн дэлгэц гарч байгаа эсэх

import 'package:flutter_test/flutter_test.dart';
import 'package:hoolgo/main.dart';

void main() {
  testWidgets('Эхлэлийн дэлгэц харагдана', (tester) async {
    await tester.pumpWidget(const HoolGoApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ХоолГо'), findsOneWidget);
    expect(find.text('ЭХЛЭХ'), findsOneWidget);
  });
}
