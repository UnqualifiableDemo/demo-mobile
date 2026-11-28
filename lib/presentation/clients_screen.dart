import 'package:material_ui/material_ui.dart';

import '../domain/client.dart';
import '../domain/client_repository.dart';
import 'client_card.dart';
import 'client_form.dart';
import 'shared.dart';
import 'theme/app_theme.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key, required this.repository});

  final ClientRepository repository;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  late Future<List<Client>> _clients = widget.repository.findAll();
  String? _openCard;
  int _openSide = 0;
  String? _deleteMessage;

  void _slide(String id, int side) => setState(() {
    _openCard = side == 0 ? null : id;
    _openSide = side;
  });

  void _refresh() {
    final clients = widget.repository.findAll();
    setState(() {
      _clients = clients;
    });
  }

  Future<void> _openForm([Client? current]) async {
    _slide('', 0);
    setState(() => _deleteMessage = null);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => _ClientFlowPage(
          repository: widget.repository,
          current: current,
          close: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (mounted) _refresh();
  }

  Future<void> _delete(Client client) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => identified(
        'delete_confirmation_dialog',
        AlertDialog(
          scrollable: true,
          title: const Text('Supprimer le client'),
          content: Text(
            '${client.fullName}\n\nConfirmez la suppression de ce client.',
          ),
          actions: [
            identifiedControl(
              'cancel_delete_button',
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('ANNULER'),
              ),
            ),
            identifiedControl(
              'confirm_delete_button',
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('SUPPRIMER'),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed != true) return;

    try {
      await widget.repository.delete(client.id);
      if (!mounted) return;
      _slide('', 0);
      _refresh();
      setState(
        () => _deleteMessage = '${client.fullName} a été supprimé de la liste.',
      );
    } catch (_) {
      if (mounted) _notice(const Text('Impossible de supprimer le client.'));
    }
  }

  void _notice(Widget message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: message));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: identified(
      'clients_screen',
      Column(
        children: [
          const PageHeader('Mes clients'),
          Expanded(
            child: PageBody(
              child: FutureBuilder<List<Client>>(
                future: _clients,
                builder: (context, snapshot) {
                  final clients = snapshot.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(Spacing.gutter),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: identifiedControl(
                            'new_client_button',
                            FilledButton(
                              onPressed: _openForm,
                              child: const Text('NOUVEAU CLIENT'),
                            ),
                          ),
                        ),
                      ),
                      if (snapshot.hasError)
                        Padding(
                          padding: const EdgeInsets.all(Spacing.gutter),
                          child: TextButton(
                            onPressed: _refresh,
                            child: const Text('RÉESSAYER LE CHARGEMENT'),
                          ),
                        )
                      else if (clients != null) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Spacing.gutter,
                            0,
                            Spacing.gutter,
                            Spacing.field,
                          ),
                          child: identified(
                            'clients_count',
                            Text(
                              clients.length == 1
                                  ? '1 client enregistré'
                                  : '${clients.length} clients enregistrés',
                              style: AppTheme.label,
                            ),
                          ),
                        ),
                        if (_deleteMessage case final String message)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Spacing.gutter,
                              0,
                              Spacing.gutter,
                              Spacing.field,
                            ),
                            child: Semantics(
                              identifier: 'success_message',
                              liveRegion: true,
                              child: Text(message),
                            ),
                          ),
                        Expanded(
                          child: identified(
                            'clients_list',
                            ListView.builder(
                              itemCount: clients.isEmpty ? 1 : clients.length,
                              padding: const EdgeInsets.symmetric(
                                horizontal: Spacing.gutter,
                              ),
                              itemBuilder: (context, index) {
                                if (clients.isEmpty) {
                                  return identified(
                                    'empty_clients_message',
                                    const Text('Aucun client enregistré'),
                                  );
                                }
                                final client = clients[index];
                                return ClientCard(
                                  key: ValueKey(client.id),
                                  client: client,
                                  openSide: _openCard == client.id
                                      ? _openSide
                                      : 0,
                                  onSlide: (side) => _slide(client.id, side),
                                  onEdit: () => _openForm(client),
                                  onDelete: () => _delete(client),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ClientFlowPage extends StatefulWidget {
  const _ClientFlowPage({
    required this.repository,
    required this.current,
    required this.close,
  });

  final ClientRepository repository;
  final Client? current;
  final VoidCallback close;

  @override
  State<_ClientFlowPage> createState() => _ClientFlowPageState();
}

class _ClientFlowPageState extends State<_ClientFlowPage> {
  Client? _saved;

  @override
  Widget build(BuildContext context) => _saved == null
      ? ClientForm(
          repository: widget.repository,
          client: widget.current,
          onSaved: (client) => setState(() => _saved = client),
          onCancel: widget.close,
        )
      : Scaffold(
          body: Column(
            children: [
              PageHeader(
                widget.current == null
                    ? 'Nouveau client'
                    : 'Modifier le client',
              ),
              Expanded(
                child: PageBody(
                  child: ListView(
                    padding: const EdgeInsets.all(Spacing.gutter),
                    children: [
                      identified(
                        'success_message',
                        Text(
                          widget.current == null
                              ? 'Client enregistré'
                              : 'Client modifié',
                          style: AppTheme.section,
                        ),
                      ),
                      const SizedBox(height: Spacing.gap),
                      Text(_saved!.fullName),
                      const SizedBox(height: Spacing.gutter),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: identifiedControl(
                          'back_to_clients_button',
                          FilledButton(
                            onPressed: widget.close,
                            child: const Text('RETOUR AUX CLIENTS'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
}
