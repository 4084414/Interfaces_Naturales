import 'package:flutter_test/flutter_test.dart';
import 'package:interfacesnaturales/main.dart';

void main() {
  testWidgets('El botón Añadir agrega un elemento a la lista', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiAplicacion());
    await tester.tap(find.text('Añadir'));
    await tester.pump();

    expect(find.text('Elemento 1'), findsOneWidget);
  });

  testWidgets('El botón Ayuda ejecuta la orden de ayuda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiAplicacion());
    await tester.tap(find.text('Ayuda'));
    await tester.pump();

    expect(find.text('Última orden: ayuda'), findsOneWidget);
  });
}
