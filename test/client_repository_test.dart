import 'package:demo_mobile/data/in_memory_client_repository.dart';
import 'package:demo_mobile/domain/client.dart';
import 'package:demo_mobile/domain/client_repository.dart';
import 'package:flutter_test/flutter_test.dart';

ClientDetails details({
  String email = '  Ada@exemple.fr  ',
  String lastname = '  Martin  ',
  String firstname = '  Ada  ',
}) => ClientDetails(
  civility: Civility.female,
  lastname: lastname,
  firstname: firstname,
  email: email,
  phone: '  ',
  city: ' Paris ',
  customerType: CustomerType.professional,
  emailNotifications: true,
  smsNotifications: false,
);

void main() {
  test(
    'le dépôt normalise, modifie et supprime avec un identifiant stable',
    () async {
      final repository = InMemoryClientRepository();
      expect(await repository.findAll(), isEmpty);
      final ada = await repository.create(details());
      expect(ada.fullName, 'Ada Martin');
      expect(ada.email, 'Ada@exemple.fr');
      expect(ada.city, 'Paris');
      expect(ada.phone, isNull);
      expect(ada.emailNotifications, isTrue);
      expect(ada.smsNotifications, isFalse);
      final updated = await repository.update(
        ada.id,
        details(firstname: 'Lou'),
      );
      expect(updated.id, ada.id);
      expect((await repository.findById(ada.id))?.fullName, 'Lou Martin');
      expect(await repository.findAll(), hasLength(1));
      await repository.delete(ada.id);
      expect(await repository.findById(ada.id), isNull);
      expect((await repository.create(details())).id, isNot(ada.id));
      expect(await InMemoryClientRepository().findAll(), isEmpty);
    },
  );

  test(
    'les créations et modifications invalides laissent les données intactes',
    () async {
      final repository = InMemoryClientRepository();
      final args = [
        details(lastname: ' '),
        details(firstname: ' '),
        details(email: ' '),
        details(email: 'incorrect'),
        details(email: 'ada.@exemple.fr'),
        details(email: 'ada@exemple..fr'),
      ];
      for (final invalid in args) {
        await expectLater(
          repository.create(invalid),
          throwsA(isA<ClientValidationException>()),
        );
      }
      expect(await repository.findAll(), isEmpty);
      final ada = await repository.create(details());
      final lou = await repository.create(details(email: 'lou@exemple.fr'));
      final duplicate = details(email: '  ADA@exemple.FR  ');
      await expectLater(
        repository.create(duplicate),
        throwsA(isA<ClientValidationException>()),
      );
      await expectLater(
        repository.update(lou.id, duplicate),
        throwsA(isA<ClientValidationException>()),
      );
      expect(await repository.findById(lou.id), same(lou));
      expect(await repository.findById(ada.id), same(ada));
    },
  );
}
