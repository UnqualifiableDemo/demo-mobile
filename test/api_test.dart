import 'dart:async';
import 'dart:convert';

import 'package:demo_mobile/data/api_client.dart';
import 'package:demo_mobile/data/api_client_repository.dart';
import 'package:demo_mobile/domain/client.dart';
import 'package:demo_mobile/domain/client_repository.dart';
import 'package:demo_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'client_app_test.dart' show id, input, tap;
import 'client_repository_test.dart' show details;

const uuid = '41342abc-a123-46a8-b049-1d0627e7b888';
const origin = 'http://example.test:8000';
final entity = {
  ...clientPayload(details()),
  'id': uuid,
  'phone': '0123',
  'city': null,
};
http.Response reply(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);
ApiClientRepository repository(
  Future<http.Response> Function(http.Request) handler, {
  String url = origin,
  Duration? timeout,
}) {
  final api = ApiClient(
    url,
    client: MockClient(handler),
    timeout: timeout ?? const Duration(seconds: 10),
  );
  addTearDown(api.close);
  return ApiClientRepository(api);
}

void main() {
  test('énumérations, accents, champs nuls et téléphone texte', () {
    for (final civility in Civility.values) {
      for (final type in CustomerType.values) {
        final json = {
          ...entity,
          'civility': civility.name,
          'customerType': type.name,
          'firstname': 'Élodie',
        };
        final client = parseClient(json);
        expect(client.id, uuid);
        expect(client.phone, '0123');
        expect(client.city, isNull);
        expect(clientPayload(client), Map.of(json)..remove('id'));
      }
    }
    for (final bad in [
      {'id': '42'},
      {'civility': 'Mme.'},
      {'emailNotifications': 1},
    ]) {
      expect(
        () => parseClient({...entity, ...bad}),
        throwsA(ClientFailure.response),
      );
    }
  });
  test('CRUD et contrats des requêtes', () async {
    final methods = <String>[];
    final repo = repository((request) async {
      methods.add(request.method);
      expect(request.headers['Accept'], 'application/json');
      final item = methods.length >= 3;
      expect(
        request.url.toString(),
        '$origin/api/v1/clients${item ? "/$uuid" : ""}',
      );
      if (request.method == 'GET') return reply(item ? entity : [entity]);
      if (request.method == 'DELETE') return http.Response('', 204);
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(request.body), clientPayload(details()));
      return reply(entity, request.method == 'POST' ? 201 : 200);
    });
    expect((await repo.create(details())).id, uuid);
    expect((await repo.findAll()).single.phone, '0123');
    expect((await repo.findById(uuid))!.city, isNull);
    expect((await repo.update(uuid, details())).id, uuid);
    await repo.delete(uuid);
    expect(methods, ['POST', 'GET', 'GET', 'PUT', 'DELETE']);
  });
  test('configuration explicite obligatoire', () async {
    for (final address in [
      '',
      'localhost:8000',
      'http://example.org/api',
      'ftp://test',
      'http://test:99999',
    ]) {
      await expectLater(
        repository(
          (_) async => fail('appel inattendu'),
          url: address,
        ).findAll(),
        throwsA(ClientFailure.configuration),
      );
    }
  });
  for (final (status, code, error) in [
    (404, 'CLIENT_NOT_FOUND', ClientFailure.missing),
    (422, 'INVALID_FIELD', ClientFailure.invalid),
    (422, 'INVALID_REQUEST', ClientFailure.invalid),
    (500, 'INTERNAL_ERROR', ClientFailure.server),
    (201, '', ClientFailure.response),
  ]) {
    test('PUT $status $code', () async {
      final repo = repository((_) async => reply({'code': code}, status));
      await expectLater(repo.update(uuid, details()), throwsA(error));
      if (status == 404) expect(await repo.findById(uuid), isNull);
    });
  }
  test('délai borné', () async {
    final repo = repository(
      (_) => Completer<http.Response>().future,
      timeout: Duration.zero,
    );
    await expectLater(repo.findAll(), throwsA(ClientFailure.timeout));
  });
  testWidgets(
    'chargement, erreur, reprise et actualisation depuis une liste vide',
    (tester) async {
      int calls = 0;
      final first = Completer<http.Response>();
      final repo = repository((_) async {
        calls++;
        if (calls == 1) return first.future;
        return reply(calls == 2 ? [] : [entity]);
      });
      await tester.pumpWidget(DemoApp(repository: repo));
      expect(id('clients_loading'), findsOneWidget);
      first.completeError(http.ClientException('hors ligne'));
      await tester.pumpAndSettle();
      expect(id('network_error'), findsOneWidget);
      expect(id('empty_clients_message'), findsNothing);
      await tap(tester, id('retry_clients_button'));
      expect(id('empty_clients_message'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      for (final key in [
        'client_card',
        'client_name',
        'client_email',
        'edit_client',
      ]) {
        expect(id('${key}_$uuid'), findsOneWidget);
      }
      await tester.drag(id('client_card_$uuid'), const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(id('delete_client_$uuid'), findsOneWidget);
    },
  );
  testWidgets('409 conserve la saisie et évite la double soumission', (
    tester,
  ) async {
    final write = Completer<http.Response>();
    int writes = 0;
    final repo = repository((request) async {
      if (request.method == 'GET') return reply([entity]);
      writes++;
      return write.future;
    });
    await tester.pumpWidget(DemoApp(repository: repo));
    await tester.pumpAndSettle();
    await tap(tester, id('edit_client_$uuid'));
    await tester.enterText(input('email_input'), 'lou@example.org');
    await tester.tap(id('save_client_button'));
    await tester.pump();
    expect(id('client_saving'), findsOneWidget);
    await tester.tap(id('save_client_button'));
    write.complete(reply({'code': 'EMAIL_ALREADY_EXISTS'}, 409));
    await tester.pumpAndSettle();
    expect(writes, 1);
    expect(id('email_error'), findsOneWidget);
    expect(find.text('lou@example.org'), findsOneWidget);
    expect(id('success_message'), findsNothing);
  });
  testWidgets('écriture incertaine suivie uniquement d’une lecture', (
    tester,
  ) async {
    final methods = <String>[];
    final repo = repository((request) async {
      methods.add(request.method);
      if (request.method == 'PUT')
        throw http.ClientException('connexion perdue');
      return reply(request.url.path.endsWith(uuid) ? entity : [entity]);
    });
    await tester.pumpWidget(DemoApp(repository: repo));
    await tester.pumpAndSettle();
    await tap(tester, id('edit_client_$uuid'));
    await tap(tester, id('save_client_button'));
    expect(id('network_error'), findsOneWidget);
    await tap(tester, id('save_client_button'));
    expect(methods, ['GET', 'PUT', 'GET']);
    expect(id('verification_result'), findsOneWidget);
    expect(id('success_message'), findsNothing);
  });

  testWidgets('500 ne présente ni liste vide ni détails internes', (
    tester,
  ) async {
    final repo = repository(
      (_) async =>
          reply({'code': 'INTERNAL_ERROR', 'detail': 'trace technique'}, 500),
    );
    await tester.pumpWidget(DemoApp(repository: repo));
    await tester.pumpAndSettle();
    expect(id('server_error'), findsOneWidget);
    expect(id('empty_clients_message'), findsNothing);
    expect(find.text('trace technique'), findsNothing);
  });
  testWidgets('client supprimé pendant une modification', (tester) async {
    var removed = false;
    final repo = repository((request) async {
      if (request.method == 'GET') return reply(removed ? [] : [entity]);
      removed = true;
      return reply({'code': 'CLIENT_NOT_FOUND'}, 404);
    });
    await tester.pumpWidget(DemoApp(repository: repo));
    await tester.pumpAndSettle();
    await tap(tester, id('edit_client_$uuid'));
    await tap(tester, id('save_client_button'));
    expect(id('client_not_found'), findsOneWidget);
    expect(id('success_message'), findsNothing);
    await tap(tester, id('cancel_button'));
    expect(id('empty_clients_message'), findsOneWidget);
  });
  testWidgets('suppression unique et compteur après 204', (tester) async {
    int deletes = 0;
    final pending = Completer<http.Response>();
    final repo = repository((request) async {
      if (request.method == 'GET') return reply(deletes == 0 ? [entity] : []);
      deletes++;
      return pending.future;
    });
    await tester.pumpWidget(DemoApp(repository: repo));
    await tester.pumpAndSettle();
    await tester.drag(id('client_card_$uuid'), const Offset(-150, 0));
    await tester.pumpAndSettle();
    await tap(tester, id('delete_client_$uuid'));
    await tester.tap(id('confirm_delete_button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(id('client_deleting'), findsOneWidget);
    expect(id('success_message'), findsNothing);
    pending.complete(http.Response('', 204));
    await tester.pumpAndSettle();
    expect(deletes, 1);
    expect(find.text('0 clients enregistrés'), findsOneWidget);
    expect(id('success_message'), findsOneWidget);
  });
}
