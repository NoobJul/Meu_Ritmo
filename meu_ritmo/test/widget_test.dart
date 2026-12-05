import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_ritmo/main.dart';
import 'package:meu_ritmo/settings/app_settings.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets('navega entre as quatro áreas principais', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(MeuRitmoApp(settings: AppSettings()));
    await tester.pumpAndSettle();

    expect(find.text('Meu Ritmo'), findsOneWidget);

    expect(find.text('Olá! O que você precisa agora?'), findsOneWidget);

    await tester.tap(find.text('Acompanhar tarefas'));
    await tester.pumpAndSettle();
    expect(find.text('Preparar para a consulta'), findsOneWidget);

    // Conclui as três etapas que começam desmarcadas.
    for (var index = 1; index < 4; index++) {
      await tester.tap(find.byType(Checkbox).at(index));
      await tester.pump();
    }
    expect(find.textContaining('Tarefa concluída'), findsOneWidget);

    // Sai e volta: as marcações precisam continuar salvas.
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acompanhar tarefas'));
    await tester.pumpAndSettle();
    final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
    expect(checkboxes.every((checkbox) => checkbox.value == true), isTrue);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comunicar algo'));
    await tester.pumpAndSettle();
    expect(find.text('Preciso de uma pausa'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -220));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preciso de uma pausa'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tela escura'));
    await tester.pumpAndSettle();
    final settingsContext = tester.element(find.text('Configurações'));
    expect(Theme.of(settingsContext).brightness, Brightness.dark);
  });
}
