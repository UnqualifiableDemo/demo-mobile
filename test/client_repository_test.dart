import 'package:demo_mobile/data/in_memory_client_repository.dart';
import 'package:demo_mobile/domain/client.dart';
import 'package:demo_mobile/domain/client_repository.dart';
import 'package:flutter_test/flutter_test.dart';

ClientDetails details({
  String email = '  Anne@exemple.fr  ',
  String lastname = '  Aumaly  ',
  String firstname = '  Anne  ',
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
      final anne = await repository.create(details());
      expect(anne.fullName, 'Anne Aumaly');
      expect(anne.email, 'Anne@exemple.fr');
      expect(anne.city, 'Paris');
      expect(anne.phone, isNull);
      expect(anne.emailNotifications, isTrue);
      expect(anne.smsNotifications, isFalse);
      final updated = await repository.update(
        anne.id,
        details(firstname: 'Lou'),
      );
      expect(updated.id, anne.id);
      expect((await repository.findById(anne.id))?.fullName, 'Lou Aumaly');
      expect(await repository.findAll(), hasLength(1));
      await repository.delete(anne.id);
      expect(await repository.findById(anne.id), isNull);
      expect((await repository.create(details())).id, isNot(anne.id));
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
        details(email: 'anne.@exemple.fr'),
        details(email: 'anne@exemple..fr'),
      ];
      for (final invalid in args) {
        await expectLater(
          repository.create(invalid),
          throwsA(isA<ClientValidationException>()),
        );
      }
      expect(await repository.findAll(), isEmpty);
      final anne = await repository.create(details());
      final lou = await repository.create(details(email: 'lou@exemple.fr'));
      final duplicate = details(email: '  ANNE@exemple.FR  ');
      await expectLater(
        repository.create(duplicate),
        throwsA(isA<ClientValidationException>()),
      );
      await expectLater(
        repository.update(lou.id, duplicate),
        throwsA(isA<ClientValidationException>()),
      );
      expect(await repository.findById(lou.id), same(lou));
      expect(await repository.findById(anne.id), same(anne));
    },
  );
}
