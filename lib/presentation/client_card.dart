import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../domain/client.dart';
import 'shared.dart';
import 'theme/app_theme.dart';

class ClientCard extends StatefulWidget {
  const ClientCard({
    super.key,
    required this.client,
    required this.openSide,
    required this.onSlide,
    required this.onEdit,
    required this.onDelete,
  });

  final Client client;
  final int openSide;
  final ValueChanged<int> onSlide;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<ClientCard> createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> {
  static const _actionWidth = 112.0;
  double? _dragOffset;

  double get _offset => _dragOffset ?? widget.openSide * _actionWidth;

  @override
  Widget build(BuildContext context) {
    final client = widget.client;
    if (kIsWeb) {
      return Semantics(
        identifier: 'client_card_${client.id}',
        child: _face(client),
      );
    }
    final offset = _offset;
    final duration =
        _dragOffset != null || MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    final side = widget.openSide;
    return Semantics(
      identifier: 'client_card_${client.id}',
      expanded: side != 0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) {
          final offset = _offset;
          setState(() => _dragOffset = offset);
          widget.onSlide(0);
        },
        onHorizontalDragUpdate: (event) => setState(() {
          _dragOffset = (_offset + event.delta.dx).clamp(
            -_actionWidth,
            _actionWidth,
          );
        }),
        onHorizontalDragEnd: (_) {
          widget.onSlide(
            _offset.abs() >= _actionWidth / 2 ? _offset.sign.toInt() : 0,
          );
          setState(() => _dragOffset = null);
        },
        onHorizontalDragCancel: () => setState(() => _dragOffset = null),
        child: ClipRect(
          child: Stack(
            children: [
              if (offset != 0 || side != 0)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: (offset == 0 ? side > 0 : offset > 0) ? 0 : null,
                  right: (offset == 0 ? side < 0 : offset < 0) ? 0 : null,
                  width: _actionWidth,
                  child: ExcludeSemantics(
                    excluding: side == 0,
                    child: identifiedControl(
                      'delete_client_${client.id}',
                      FilledButton(
                        onPressed: side == 0 ? null : widget.onDelete,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.all(Spacing.gap),
                          disabledBackgroundColor: Palette.gold,
                          disabledForegroundColor: Palette.ink,
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.delete_outline),
                            SizedBox(height: Spacing.gap),
                            Text('SUPPRIMER'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: offset),
                duration: duration,
                curve: Curves.easeOut,
                builder: (_, position, child) => Transform.translate(
                  offset: Offset(position, 0),
                  child: child,
                ),
                child: _face(client),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _face(Client client) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: Spacing.field),
    decoration: const BoxDecoration(
      color: Palette.paper,
      border: Border(top: BorderSide(color: Palette.divider)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: Spacing.touch,
                height: Spacing.touch,
                color: Palette.ink,
                alignment: Alignment.center,
                child: Text(
                  '${client.firstname.characters.first}${client.lastname.characters.first}'
                      .toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: AppTheme.label.copyWith(color: Palette.paper),
                ),
              ),
            ),
            const SizedBox(width: Spacing.field),
            Expanded(
              child: identified(
                'client_name_${client.id}',
                Text(
                  '${client.civility.label} ${client.fullName}',
                  style: AppTheme.label.copyWith(fontSize: 20),
                ),
              ),
            ),
            identifiedControl(
              'edit_client_${client.id}',
              IconButton(
                onPressed: widget.onEdit,
                tooltip: 'Modifier ${client.fullName}',
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
            if (kIsWeb)
              identifiedControl(
                'delete_client_${client.id}',
                IconButton(
                  onPressed: widget.onDelete,
                  tooltip: 'Supprimer ${client.fullName}',
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.gap),
        Text(
          client.customerType.label.toUpperCase(),
          style: AppTheme.action.copyWith(color: Palette.goldText),
        ),
        const SizedBox(height: Spacing.small),
        identified('client_email_${client.id}', _secondary(client.email)),
        if (client.phone case final String phone) _secondary(phone),
        if (client.city case final String city) _secondary(city),
        _secondary(
          'Notifications par e-mail : ${client.emailNotifications ? 'oui' : 'non'}',
        ),
        _secondary(
          'Notifications par SMS : ${client.smsNotifications ? 'oui' : 'non'}',
        ),
      ],
    ),
  );

  Widget _secondary(String text) =>
      Text(text, style: AppTheme.body.copyWith(color: Palette.grey));
}
