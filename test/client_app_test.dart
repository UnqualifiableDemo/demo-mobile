import 'dart:ui' show CheckedState;

import 'package:demo_mobile/data/in_memory_client_repository.dart';
import 'package:demo_mobile/domain/client.dart';
import 'package:demo_mobile/main.dart';
import 'package:demo_mobile/presentation/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'client_repository_test.dart' show details;

Finder id(String identifier) => find.bySemanticsIdentifier(identifier);

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder input(String identifier) =>
    find.descendant(of: id(identifier), matching: find.byType(TextField));

void main() {
  testWidgets('création, validation, états et annulation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = InMemoryClientRepository();
    await tester.pumpWidget(DemoApp(repository: repository));
    await tester.pumpAndSettle();

    for (final identifier in [
      'clients_screen',
      'clients_list',
      'clients_count',
      'empty_clients_message',
      'new_client_button',
    ]) {
      expect(id(identifier), findsOneWidget);
    }
    await tap(tester, id('new_client_button'));
    expect(id('client_form'), findsOneWidget);
    expect(
      tester
          .widget<RadioGroup<Civility>>(find.byType(RadioGroup<Civility>))
          .groupValue,
      isNull,
    );
    expect(
      tester
          .widget<DropdownButton<CustomerType>>(
            find.byType(DropdownButton<CustomerType>),
          )
          .value,
      isNull,
    );
    await tap(tester, id('save_client_button'));
    for (final identifier in [
      'civility_error',
      'lastname_error',
      'firstname_error',
      'email_error',
      'customer_type_error',
    ]) {
      expect(id(identifier), findsOneWidget);
    }
    expect(await repository.findAll(), isEmpty);
    final radio = id('civility_female_radio');
    expect(
      tester.getSemantics(radio).getSemanticsData().flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    await tap(tester, radio);
    expect(
      tester.getSemantics(radio).getSemanticsData().flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    await tester.enterText(input('lastname_input'), ' Aumaly ');
    await tester.enterText(input('firstname_input'), ' Anne ');
    await tester.enterText(input('email_input'), 'invalide');
    await tap(tester, id('save_client_button'));
    expect(find.text('Adresse e-mail invalide.'), findsOneWidget);
    await tester.enterText(input('email_input'), ' Anne@exemple.fr ');
    await tap(tester, id('customer_type_dropdown'));
    for (final type in ['individual', 'professional', 'association']) {
      expect(id('customer_type_$type'), findsOneWidget);
    }
    await tap(tester, id('customer_type_professional'));
    final checkbox = id('email_notifications_checkbox');
    expect(
      tester
          .getSemantics(checkbox)
          .getSemanticsData()
          .flagsCollection
          .isChecked,
      CheckedState.isFalse,
    );
    await tap(tester, checkbox);
    expect(
      tester
          .getSemantics(checkbox)
          .getSemanticsData()
          .flagsCollection
          .isChecked,
      CheckedState.isTrue,
    );
    await tap(tester, checkbox);
    await tap(tester, id('sms_notifications_checkbox'));
    await tap(tester, id('save_client_button'));
    expect(find.text('Client enregistré'), findsOneWidget);
    expect(id('success_message'), findsOneWidget);
    final client = (await repository.findAll()).single;
    expect(client.fullName, 'Anne Aumaly');
    expect(client.emailNotifications, isFalse);
    expect(client.smsNotifications, isTrue);
    await tap(tester, id('back_to_clients_button'));
    expect(find.text('1 client enregistré'), findsOneWidget);
    await tap(tester, id('new_client_button'));
    await tap(tester, id('cancel_button'));
    expect(await repository.findAll(), hasLength(1));
  });

  testWidgets('édition préremplie, unicité et annulation', (tester) async {
    final repository = InMemoryClientRepository();
    final anne = await repository.create(details());
    await repository.create(details(email: 'lou@exemple.fr', firstname: 'Lou'));
    await tester.pumpWidget(DemoApp(repository: repository));
    await tester.pumpAndSettle();
    expect(find.text('2 clients enregistrés'), findsOneWidget);
    expect(id('client_name_${anne.id}'), findsOneWidget);
    expect(id('client_email_${anne.id}'), findsOneWidget);
    expect(find.text('Paris'), findsWidgets);
    final edit = id('edit_client_${anne.id}');
    await tap(tester, edit);
    expect(find.text('Modifier le client'), findsOneWidget);
    expect(find.text('Anne@exemple.fr'), findsOneWidget);
    await tester.enterText(input('email_input'), ' LOU@exemple.fr ');
    await tap(tester, id('save_client_button'));
    expect(
      find.text('Cette adresse e-mail est déjà utilisée.'),
      findsOneWidget,
    );
    await tap(tester, id('cancel_button'));
    expect(await repository.findById(anne.id), same(anne));
    await tap(tester, edit);
    await tester.enterText(input('firstname_input'), 'Alice');
    await tap(tester, id('save_client_button'));
    expect(find.text('Client modifié'), findsOneWidget);
    await tap(tester, id('back_to_clients_button'));
    expect(find.text('Mme. Alice Aumaly'), findsOneWidget);
    expect((await repository.findById(anne.id))?.firstname, 'Alice');
    expect(await repository.findAll(), hasLength(2));
  });

  testWidgets('glissement dans les deux sens et suppression confirmée', (
    tester,
  ) async {
    final repository = InMemoryClientRepository();
    final anne = await repository.create(details());
    final lou = await repository.create(details(email: 'lou@exemple.fr'));
    await tester.pumpWidget(DemoApp(repository: repository));
    await tester.pumpAndSettle();
    final card = id('client_card_${anne.id}');
    final delete = id('delete_client_${anne.id}');

    await tester.drag(card, const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(delete).dx, greaterThan(tester.getCenter(card).dx));
    expect(await repository.findAll(), hasLength(2));
    await tap(tester, delete);
    expect(id('delete_confirmation_dialog'), findsOneWidget);
    await tap(tester, id('cancel_delete_button'));
    expect(await repository.findAll(), hasLength(2));

    await tester.drag(card, const Offset(140, 0));
    await tester.pumpAndSettle();
    expect(delete, findsNothing);
    await tester.drag(card, const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(delete).dx, lessThan(tester.getCenter(card).dx));
    final otherCard = id('client_card_${lou.id}');
    await tester.drag(otherCard, const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(delete, findsNothing);
    await tap(tester, id('delete_client_${lou.id}'));
    await tap(tester, id('confirm_delete_button'));
    expect(await repository.findById(lou.id), isNull);
    expect(find.text('1 client enregistré'), findsOneWidget);
    expect(id('success_message'), findsOneWidget);
  });

  testWidgets('les actions du formulaire restent visibles avec le clavier', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(DemoApp(repository: InMemoryClientRepository()));
    await tester.pumpAndSettle();
    await tap(tester, id('new_client_button'));
    await tester.tap(input('lastname_input'));
    tester.view.viewInsets = FakeViewPadding(
      bottom: 270 * tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();

    final save = id('save_client_button');
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(410));
    final city = find.byType(TextField).last;
    await tester.ensureVisible(city);
    await tester.pumpAndSettle();
    expect(city.hitTestable(), findsOneWidget);
    expect(save.hitTestable(), findsOneWidget);
  });

  testWidgets('la liste défile verticalement avec plusieurs clients', (
    tester,
  ) async {
    final repository = InMemoryClientRepository();
    for (var index = 0; index < 7; index++) {
      await repository.create(details(email: 'client$index@exemple.fr'));
    }
    await tester.pumpWidget(DemoApp(repository: repository));
    await tester.pumpAndSettle();
    expect(find.text('7 clients enregistrés'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('client6@exemple.fr'),
      180,
      scrollable: find.byType(Scrollable),
    );
    expect(id('client_email_7'), findsOneWidget);
    expect(find.text('7 clients enregistrés'), findsOneWidget);
  });

  test('le thème applique les couleurs, Jost et les angles droits', () {
    final theme = AppTheme.light;
    expect(theme.scaffoldBackgroundColor, Palette.paper);
    expect(theme.colorScheme.primary, Palette.gold);
    expect(theme.progressIndicatorTheme.color, Palette.gold);
    expect(theme.progressIndicatorTheme.linearTrackColor, Palette.divider);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Jost');
    expect(theme.textTheme.bodyMedium?.fontWeight, FontWeight.w300);
    expect(theme.dialogTheme.shape, AppTheme.square);
    expect(theme.dialogTheme.elevation, 0);
    expect(theme.filledButtonTheme.style?.shape?.resolve({}), AppTheme.square);
    expect(theme.filledButtonTheme.style?.elevation?.resolve({}), 0);
    expect(theme.inputDecorationTheme.enabledBorder, AppTheme.border);
  });
}
