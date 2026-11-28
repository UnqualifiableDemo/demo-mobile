import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

Widget identified(String id, Widget child) =>
    Semantics(identifier: id, container: true, child: child);

Widget identifiedControl(String id, Widget child) =>
    MergeSemantics(child: identified(id, child));

class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: ColoredBox(
      color: Palette.ink,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Spacing.gutter),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Palette.gold, width: 3)),
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppTheme.heading.copyWith(color: Palette.paper),
            ),
          ),
        ),
      ),
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: child,
      ),
    ),
  );
}
