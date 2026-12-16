import 'package:material_ui/material_ui.dart';

import '../domain/client.dart';
import '../domain/client_repository.dart';
import 'shared.dart';
import 'theme/app_theme.dart';

class ClientForm extends StatefulWidget {
  const ClientForm({
    super.key,
    required this.repository,
    required this.onSaved,
    required this.onCancel,
    this.client,
  });

  final ClientRepository repository;
  final Client? client;
  final ValueChanged<Client> onSaved;
  final VoidCallback onCancel;

  @override
  State<ClientForm> createState() => _ClientFormState();
}

class _ClientFormState extends State<ClientForm> {
  final _form = GlobalKey<FormState>();
  final _civilityField = GlobalKey();
  final _typeField = GlobalKey();
  final _emailField = GlobalKey();
  late final _lastname = TextEditingController(text: widget.client?.lastname);
  late final _firstname = TextEditingController(text: widget.client?.firstname);
  late final _email = TextEditingController(text: widget.client?.email);
  late final _phone = TextEditingController(text: widget.client?.phone);
  late final _city = TextEditingController(text: widget.client?.city);
  late Civility? _civility = widget.client?.civility;
  late CustomerType? _type = widget.client?.customerType;
  late bool _emailNotifications = widget.client?.emailNotifications ?? false;
  late bool _smsNotifications = widget.client?.smsNotifications ?? false;
  bool _saving = false;
  ClientFailure? _failure;
  ClientDetails? _pending;
  String? _verification;

  Future<void> _verify(ClientDetails pending) async {
    setState(() => _saving = true);
    try {
      final current = widget.client;
      final found = current == null
          ? (await widget.repository.findAll())
                .where(
                  (c) => c.email.toLowerCase() == pending.email.toLowerCase(),
                )
                .firstOrNull
          : await widget.repository.findById(current.id);
      if (!mounted) return;
      setState(() {
        _pending = null;
        _failure = current != null && found == null
            ? ClientFailure.missing
            : null;
        _verification = found == null
            ? current == null
                  ? 'Adresse absente de la liste. Vous pouvez réessayer.'
                  : null
            : 'Client trouvé sur le serveur. Contrôlez sa fiche avant de poursuivre.';
      });
    } on ClientFailure catch (error) {
      if (mounted) setState(() => _failure = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _validated = false;
  String? _repositoryEmailError;

  @override
  void dispose() {
    for (final controller in [_lastname, _firstname, _email, _phone, _city]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_pending case final pending?) {
      await _verify(pending);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _failure = null;
      _verification = null;
      _validated = true;
      _repositoryEmailError = null;
    });
    final invalidFields = _form.currentState!.validateGranularly();
    if (_civility == null || invalidFields.isNotEmpty || _type == null) {
      final target = _civility == null
          ? _civilityField.currentContext
          : invalidFields.isNotEmpty
          ? invalidFields.first.context
          : _typeField.currentContext;
      _showErrorAt(target);
      return;
    }

    final details = ClientDetails(
      civility: _civility!,
      lastname: _lastname.text,
      firstname: _firstname.text,
      email: _email.text,
      phone: _phone.text,
      city: _city.text,
      customerType: _type!,
      emailNotifications: _emailNotifications,
      smsNotifications: _smsNotifications,
    );
    setState(() => _saving = true);
    try {
      final current = widget.client;
      final client = current == null
          ? await widget.repository.create(details)
          : await widget.repository.update(current.id, details);
      if (mounted) widget.onSaved(client);
    } on ClientValidationException catch (error) {
      if (!mounted) return;
      setState(() => _repositoryEmailError = error.message);
      _showErrorAt(_emailField.currentContext);
    } catch (error) {
      if (!mounted) return;
      final failure = error is ClientFailure ? error : ClientFailure.response;
      setState(() {
        _failure = failure;
        if (failure.uncertain) _pending = details;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showErrorAt(BuildContext? target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && target != null && target.mounted) {
        Scrollable.ensureVisible(target, alignment: 0.15);
      }
    });
  }

  Widget _error(String id, String message) => Semantics(
    identifier: id,
    liveRegion: true,
    child: Text(message, style: const TextStyle(color: Palette.goldText)),
  );

  Widget _input(
    String id,
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) => Padding(
    key: ValueKey(id),
    padding: const EdgeInsets.only(bottom: Spacing.field),
    child: FormField<String>(
      key: id == 'email' ? _emailField : null,
      initialValue: controller.text,
      validator: validator,
      forceErrorText: id == 'email' ? _repositoryEmailError : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          identified(
            '${id}_input',
            TextField(
              controller: controller,
              keyboardType: keyboard,
              textInputAction: id == 'city'
                  ? TextInputAction.done
                  : TextInputAction.next,
              decoration: InputDecoration(labelText: label),
              onChanged: (value) {
                field.didChange(value);
                if (id == 'email' && _repositoryEmailError != null) {
                  setState(() => _repositoryEmailError = null);
                }
              },
            ),
          ),
          if (field.errorText case final String message)
            _error('${id}_error', message),
        ],
      ),
    ),
  );

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(top: Spacing.field, bottom: Spacing.field),
    child: Semantics(header: true, child: Text(title, style: AppTheme.section)),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      body: identified(
        'client_form',
        Column(
          children: [
            PageHeader(
              widget.client == null ? 'Nouveau client' : 'Modifier le client',
            ),
            Expanded(
              child: PageBody(
                child: AbsorbPointer(
                  absorbing: _saving,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.gutter,
                    ),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Form(
                        key: _form,
                        autovalidateMode: _validated
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _section('Identité du client'),
                            const Text('Civilité', style: AppTheme.label),
                            RadioGroup<Civility>(
                              key: _civilityField,
                              groupValue: _civility,
                              onChanged: (value) =>
                                  setState(() => _civility = value),
                              child: Wrap(
                                children: [
                                  for (final value in Civility.values)
                                    SizedBox(
                                      width: 120,
                                      child: identifiedControl(
                                        'civility_${value.name}_radio',
                                        RadioListTile<Civility>(
                                          value: value,
                                          title: Text(value.label),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_validated && _civility == null)
                              _error(
                                'civility_error',
                                'La civilité est obligatoire.',
                              ),
                            const SizedBox(height: Spacing.field),
                            _input(
                              'lastname',
                              'Nom',
                              _lastname,
                              validator: ClientValidation.lastname,
                            ),
                            _input(
                              'firstname',
                              'Prénom',
                              _firstname,
                              validator: ClientValidation.firstname,
                            ),
                            _input(
                              'email',
                              'Adresse e-mail',
                              _email,
                              keyboard: TextInputType.emailAddress,
                              validator: ClientValidation.email,
                            ),
                            _input(
                              'phone',
                              'Téléphone',
                              _phone,
                              keyboard: TextInputType.phone,
                            ),
                            _input('city', 'Ville', _city),
                            const Divider(height: 1),
                            _section('Classification'),
                            InputDecorator(
                              key: _typeField,
                              decoration: const InputDecoration(
                                labelText: 'Type de client',
                              ),
                              isEmpty: false,
                              child: identified(
                                'customer_type_dropdown',
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<CustomerType>(
                                    value: _type,
                                    hint: const Text('Sélectionner'),
                                    isExpanded: true,
                                    dropdownColor: AppTheme.dropdownColor,
                                    borderRadius: AppTheme.dropdownRadius,
                                    elevation: AppTheme.dropdownElevation,
                                    focusColor: AppTheme.dropdownFocusColor,
                                    style: AppTheme.dropdownText,
                                    items: [
                                      for (final type in CustomerType.values)
                                        DropdownMenuItem(
                                          value: type,
                                          child: identified(
                                            'customer_type_${type.name}',
                                            Text(type.label),
                                          ),
                                        ),
                                    ],
                                    selectedItemBuilder: (_) => [
                                      for (final type in CustomerType.values)
                                        Text(type.label),
                                    ],
                                    onChanged: (value) =>
                                        setState(() => _type = value),
                                  ),
                                ),
                              ),
                            ),
                            if (_validated && _type == null)
                              _error(
                                'customer_type_error',
                                'Le type de client est obligatoire.',
                              ),
                            const SizedBox(height: Spacing.gutter),
                            const Divider(height: 1),
                            _section('Préférences de communication'),
                            identifiedControl(
                              'email_notifications_checkbox',
                              CheckboxListTile(
                                value: _emailNotifications,
                                title: const Text('Notifications par e-mail'),
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (value) => setState(
                                  () => _emailNotifications = value!,
                                ),
                              ),
                            ),
                            identifiedControl(
                              'sms_notifications_checkbox',
                              CheckboxListTile(
                                value: _smsNotifications,
                                title: const Text('Notifications par SMS'),
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (value) =>
                                    setState(() => _smsNotifications = value!),
                              ),
                            ),
                            const SizedBox(height: Spacing.gutter),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_saving)
              identified('client_saving', const LinearProgressIndicator()),
            if (_failure case final failure?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter),
                child: _error(
                  failure.identifier,
                  _pending == null
                      ? failure.message
                      : '${failure.message} Enregistrement incertain. Vérifiez avant de réessayer.',
                ),
              ),
            if (_verification case final message?)
              identified('verification_result', Text(message)),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.gutter,
                  vertical: Spacing.gap,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: Spacing.gap,
                  children: [
                    identifiedControl(
                      'cancel_button',
                      TextButton(
                        onPressed: _saving ? null : widget.onCancel,
                        child: const Text('ANNULER'),
                      ),
                    ),
                    identifiedControl(
                      'save_client_button',
                      FilledButton(
                        onPressed: _saving || _failure == ClientFailure.missing
                            ? null
                            : _save,
                        child: Text(
                          _pending != null ? 'VÉRIFIER' : 'ENREGISTRER',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
