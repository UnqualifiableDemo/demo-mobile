import 'client.dart';

enum ClientField { lastname, firstname, email }

class ClientValidationException implements Exception {
  const ClientValidationException(this.field, this.message);
  final ClientField field;
  final String message;
}

abstract interface class ClientRepository {
  Future<Client> create(ClientDetails details);
  Future<List<Client>> findAll();
  Future<Client?> findById(String id);
  Future<Client> update(String id, ClientDetails details);
  Future<void> delete(String id);
}

class ClientValidation {
  static final _emailPattern = RegExp(
    r"^[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*"
    r'@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+'
    r'[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$',
    caseSensitive: false,
  );

  static String? lastname(String? value) =>
      (value ?? '').trim().isEmpty ? 'Le nom est obligatoire.' : null;

  static String? firstname(String? value) =>
      (value ?? '').trim().isEmpty ? 'Le prénom est obligatoire.' : null;

  static String? email(String? value) {
    final address = (value ?? '').trim();
    if (address.isEmpty) return 'L’adresse e-mail est obligatoire.';
    if (!_emailPattern.hasMatch(address)) return 'Adresse e-mail invalide.';
    return null;
  }

  static void check(ClientDetails details) {
    final errors = {
      ClientField.lastname: lastname(details.lastname),
      ClientField.firstname: firstname(details.firstname),
      ClientField.email: email(details.email),
    };
    for (final entry in errors.entries) {
      if (entry.value case final String message) {
        throw ClientValidationException(entry.key, message);
      }
    }
  }
}
