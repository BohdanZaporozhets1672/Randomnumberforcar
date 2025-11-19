import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:untitled/main.dart'; // ← свій шлях

void main() {
  testWidgets('Генератор українських автомобільних номерів — повний тест',
          (WidgetTester tester) async {
        await tester.pumpWidget(const WorldPlatesApp());

        // Початковий стан
        expect(find.byKey(const Key('generate_button')), findsOneWidget);
        expect(find.byKey(const Key('plate_text')), findsOneWidget);

        // Перевіряємо, що є номер у форматі XX 1234 XX
        final Text plateWidget =
        tester.widget(find.byKey(const Key('plate_text')));
        final String oldPlate = plateWidget.data!;
        expect(oldPlate, matches(RegExp(r'[A-Z]{2} \d{4} [A-Z]{2}')));

        // Генеруємо новий номер
        await tester.tap(find.byKey(const Key('generate_button')));
        await tester.pumpAndSettle();

        final Text newPlateWidget =
        tester.widget(find.byKey(const Key('plate_text')));
        final String newPlate = newPlateWidget.data!;
        expect(newPlate, isNot(equals(oldPlate)));
      });
}
