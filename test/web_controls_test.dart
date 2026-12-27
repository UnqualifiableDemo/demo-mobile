import 'dart:async';

import 'package:demo_mobile/data/in_memory_client_repository.dart';
import 'package:demo_mobile/domain/client.dart';
import 'package:demo_mobile/main.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'client_repository_test.dart' show details;

class _Repository extends InMemoryClientRepository {
  final loading = Completer<void>();
  final deleting = Completer<void>();

  @override
  Future<List<Client>> findAll() async {
    await loading.future;
    return super.findAll();
  }

  @override
  Future<void> delete(String id) async {
    await deleting.future;
    await super.delete(id);
  }
}

void main() {
  testWidgets('actions de liste selon la plateforme et les écritures', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _Repository();
    await tester.pumpWidget(DemoApp(repository: repository));
    final refresh = find.bySemanticsIdentifier('refresh_clients_button');
    final button = find.widgetWithText(TextButton, 'RAFRAÎCHIR');
    if (kIsWeb) {
      expect(refresh, findsOneWidget);
      expect(tester.widget<TextButton>(button).onPressed, isNull);
    } else {
      expect(refresh, findsNothing);
    }
    repository.loading.complete();
    await tester.pumpAndSettle();
    expect(find.text('Aucun client enregistré'), findsOneWidget);
    final client = await repository.create(details());
    if (kIsWeb) {
      await tester.tap(refresh);
    } else {
      await tester.drag(find.byType(ListView), const Offset(0, 400));
    }
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsIdentifier('edit_client_${client.id}'),
      findsOneWidget,
    );
    final delete = find.bySemanticsIdentifier('delete_client_${client.id}');
    if (!kIsWeb) {
      expect(delete, findsNothing);
      return;
    }
    expect(delete, findsOneWidget);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsIdentifier('confirm_delete_button'));
    await tester.pump();
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    repository.deleting.complete();
    await tester.pumpAndSettle();
    expect(delete, findsNothing);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
  });
}
