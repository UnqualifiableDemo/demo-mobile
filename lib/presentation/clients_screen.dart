import 'package:flutter/foundation.dart' show kIsWeb;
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

  bool _deleting = false;

  Future<void> _refresh() async {
    final clients = widget.repository.findAll();
    setState(() {
      _clients = clients;
      _openCard = null;
    });
    try {
      await clients;
    } catch (_) {
      // FutureBuilder affiche l’erreur, y compris pendant une actualisation.
    }
  }

  Future<void> _reloadList() {
    setState(() => _deleteMessage = null);
    return _refresh();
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
    if (_deleting) return;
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
    if (!mounted || confirmed != true || _deleting) return;

    setState(() {
      _deleting = true;
      _deleteMessage = null;
    });
    try {
      await widget.repository.delete(client.id);
      if (!mounted) return;
      _slide('', 0);
      await _refresh();
      if (!mounted) return;
      setState(
        () => _deleteMessage = '${client.fullName} a été supprimé de la liste.',
      );
    } catch (error) {
      if (!mounted) return;
      final failure = error is ClientFailure ? error : ClientFailure.response;
      _notice(
        identified(
          failure.identifier,
          Text(
            failure.uncertain
                ? '${failure.message} Suppression à vérifier dans la liste.'
                : failure.message,
          ),
        ),
      );
      await _refresh();
    } finally {
      if (mounted) setState(() => _deleting = false);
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
                  final failure = snapshot.error is ClientFailure
                      ? snapshot.error as ClientFailure
                      : ClientFailure.response;
                  final waiting =
                      snapshot.connectionState == ConnectionState.waiting;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(Spacing.gutter),
                        child: Wrap(
                          spacing: Spacing.gap,
                          runSpacing: Spacing.gap,
                          children: [
                            identifiedControl(
                              'new_client_button',
                              FilledButton(
                                onPressed: _deleting || (kIsWeb && waiting)
                                    ? null
                                    : _openForm,
                                child: const Text('NOUVEAU CLIENT'),
                              ),
                            ),
                            if (kIsWeb)
                              identifiedControl(
                                'refresh_clients_button',
                                TextButton.icon(
                                  onPressed: _deleting || waiting
                                      ? null
                                      : _reloadList,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('RAFRAÎCHIR'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_deleting)
                        identified(
                          'client_deleting',
                          const LinearProgressIndicator(),
                        ),
                      if (waiting && clients == null)
                        identified(
                          'clients_loading',
                          const Center(child: CircularProgressIndicator()),
                        )
                      else if (snapshot.hasError)
                        Padding(
                          padding: const EdgeInsets.all(Spacing.gutter),
                          child: Column(
                            children: [
                              identified(
                                failure.identifier,
                                Text(failure.message),
                              ),
                              identifiedControl(
                                'retry_clients_button',
                                TextButton(
                                  onPressed: _refresh,
                                  child: const Text('RÉESSAYER LE CHARGEMENT'),
                                ),
                              ),
                            ],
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
                            AbsorbPointer(
                              absorbing: _deleting || waiting,
                              child: RefreshIndicator(
                                onRefresh: _reloadList,
                                child: ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  itemCount: clients.isEmpty
                                      ? 1
                                      : clients.length,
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
                                      onSlide: (side) =>
                                          _slide(client.id, side),
                                      onEdit: () => _openForm(client),
                                      onDelete: () => _delete(client),
                                    );
                                  },
                                ),
                              ),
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
