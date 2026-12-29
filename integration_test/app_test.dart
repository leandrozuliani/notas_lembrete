import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notas_lembretes/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cria, edita e exclui uma anotação no aparelho', (tester) async {
    final stamp = DateTime.now().millisecondsSinceEpoch.toString();
    final title = 'Teste $stamp';
    final edited = 'Editada $stamp';

    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    await tester.tap(find.text('Nova nota'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Preencha o título e o conteúdo.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), title);
    await tester.enterText(find.byType(TextField).at(1), 'Conteúdo do teste');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);

    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), edited);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text(edited), findsOneWidget);
    expect(find.text(title), findsNothing);

    await tester.tap(find.text(edited));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(find.text(edited), findsNothing);
  });
}
