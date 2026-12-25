import '../domain/client.dart';
import '../domain/client_repository.dart';
import 'api_client.dart';

const _civilites = {Civility.male: 'monsieur', Civility.female: 'madame'};
const _types = {
  CustomerType.individual: 'particulier',
  CustomerType.professional: 'professionnel',
  CustomerType.association: 'association',
};

Map<String, Object?> clientPayload(ClientDetails details) => {
  'civilite': _civilites[details.civility]!,
  'nom': details.lastname,
  'prenom': details.firstname,
  'mail': details.email,
  'telephone': details.phone,
  'ville': details.city,
  'typeClient': _types[details.customerType]!,
  'notificationsMail': details.emailNotifications,
  'notificationsSms': details.smsNotifications,
};

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  caseSensitive: false,
);

Client parseClient(Object? value, {String? expectedId}) {
  if (value case {
    'id': String id,
    'civilite': String civility,
    'nom': String lastname,
    'prenom': String firstname,
    'mail': String email,
    'telephone': String? phone,
    'ville': String? city,
    'typeClient': String type,
    'notificationsMail': bool mail,
    'notificationsSms': bool sms,
  }) {
    if (!_uuid.hasMatch(id) || (expectedId != null && id != expectedId))
      throw ClientFailure.response;
    try {
      return Client(
        id,
        ClientDetails(
          civility: _civilites.keys.firstWhere(
            (key) => _civilites[key] == civility,
          ),
          lastname: lastname,
          firstname: firstname,
          email: email,
          phone: phone,
          city: city,
          customerType: _types.keys.firstWhere((key) => _types[key] == type),
          emailNotifications: mail,
          smsNotifications: sms,
        ),
      );
    } on StateError {
      throw ClientFailure.response;
    }
  }
  throw ClientFailure.response;
}

class ApiClientRepository implements ClientRepository {
  ApiClientRepository(this.api);
  final ApiClient api;

  String _path(String id) {
    if (!_uuid.hasMatch(id)) throw ClientFailure.response;
    return 'clients/$id';
  }

  @override
  Future<List<Client>> findAll() async {
    final data = await api.request('GET', 'clients', 200);
    if (data is! List) throw ClientFailure.response;
    return data.map(parseClient).toList(growable: false);
  }

  @override
  Future<Client?> findById(String id) async {
    try {
      return parseClient(
        await api.request('GET', _path(id), 200),
        expectedId: id,
      );
    } on ClientFailure catch (error) {
      if (error == ClientFailure.missing) return null;
      rethrow;
    }
  }

  @override
  Future<Client> create(ClientDetails details) async => parseClient(
    await api.request('POST', 'clients', 201, body: clientPayload(details)),
  );

  @override
  Future<Client> update(String id, ClientDetails details) async => parseClient(
    await api.request('PUT', _path(id), 200, body: clientPayload(details)),
    expectedId: id,
  );

  @override
  Future<void> delete(String id) async {
    await api.request('DELETE', _path(id), 204);
  }
}
