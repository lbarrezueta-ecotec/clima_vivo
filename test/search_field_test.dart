import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:clima_vivo/widgets/search_field.dart';

/// Envuelve el campo en lo minimo necesario para que se pueda dibujar.
Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  );
}

void main() {
  group('SearchField', () {
    testWidgets('muestra error cuando se envia vacio', (WidgetTester tester) async {
      String? submitted;
      await tester.pumpWidget(
        _wrap(SearchField(onSubmit: (String value) => submitted = value)),
      );

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();

      expect(find.text('Escribe el nombre de una ciudad.'), findsOneWidget);
      expect(submitted, isNull);
    });

    testWidgets('exige al menos dos letras', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(SearchField(onSubmit: (_) {})),
      );

      await tester.enterText(find.byType(TextFormField), 'Q');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();

      expect(find.text('Usa al menos 2 letras.'), findsOneWidget);
    });

    testWidgets('rechaza numeros y simbolos', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(SearchField(onSubmit: (_) {})),
      );

      await tester.enterText(find.byType(TextFormField), 'Quito123');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();

      expect(
        find.text('Solo se permiten letras, espacios y guiones.'),
        findsOneWidget,
      );
    });

    testWidgets('envia la ciudad recortando los espacios', (WidgetTester tester) async {
      String? submitted;
      await tester.pumpWidget(
        _wrap(SearchField(onSubmit: (String value) => submitted = value)),
      );

      await tester.enterText(find.byType(TextFormField), '  Quito  ');
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();

      expect(submitted, 'Quito');
    });

    testWidgets('acepta nombres con tilde y guion', (WidgetTester tester) async {
      String? submitted;
      await tester.pumpWidget(
        _wrap(SearchField(onSubmit: (String value) => submitted = value)),
      );

      await tester.enterText(find.byType(TextFormField), 'Bogotá');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(submitted, 'Bogotá');
    });
  });
}
