import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:preco_facil_android/main.dart';

void main() {
  testWidgets('abre o endereço publicado uma vez e permite reabertura', (
    tester,
  ) async {
    final opened = <Uri>[];
    final first = Completer<bool>();
    await tester.pumpWidget(
      PrecoFacilApp(
        open: (uri) async {
          opened.add(uri);
          return opened.length == 1 ? first.future : true;
        },
      ),
    );
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    first.complete(true);
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://leitor-precos.apps.grok.bot/');
    await tester.tap(find.text('Abrir leitor'));
    await tester.pumpAndSettle();
    expect(opened, [readerUri, readerUri]);
  });

  for (final platformError in [false, true]) {
    testWidgets('recupera de falha de abertura (exceção: $platformError)', (
      tester,
    ) async {
      var attempts = 0;
      await tester.pumpWidget(
        PrecoFacilApp(
          open: (_) async {
            if (++attempts > 1) return true;
            if (platformError) throw PlatformException(code: 'NO_BROWSER');
            return false;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Não foi possível abrir'), findsOneWidget);
      await tester.tap(find.text('Abrir leitor'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.textContaining('Não foi possível abrir'), findsNothing);
    });
  }
}
