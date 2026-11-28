import '../domain/client.dart';
import '../domain/client_repository.dart';

class InMemoryClientRepository implements ClientRepository {
  final _clients = <String, Client>{};
  int _nextId = 1;

  @override
  Future<Client> create(ClientDetails details) async {
    _validate(details);
    final client = Client('${_nextId++}', details);
    _clients[client.id] = client;
    return client;
  }

  @override
  Future<List<Client>> findAll() async => List.unmodifiable(_clients.values);

  @override
  Future<Client?> findById(String id) async => _clients[id];

  @override
  Future<Client> update(String id, ClientDetails details) async {
    if (!_clients.containsKey(id)) throw StateError('Client introuvable.');
    _validate(details, currentId: id);
    return _clients[id] = Client(id, details);
  }

  @override
  Future<void> delete(String id) async {
    _clients.remove(id);
  }

  void _validate(ClientDetails details, {String? currentId}) {
    ClientValidation.check(details);
    final email = details.email.toLowerCase();
    if (_clients.values.any(
      (client) => client.id != currentId && client.email.toLowerCase() == email,
    )) {
      throw const ClientValidationException(
        ClientField.email,
        'Cette adresse e-mail est déjà utilisée.',
      );
    }
  }
}
