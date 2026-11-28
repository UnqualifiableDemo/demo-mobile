import 'package:material_ui/material_ui.dart';

import 'data/in_memory_client_repository.dart';
import 'domain/client_repository.dart';
import 'presentation/clients_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() => runApp(DemoApp(repository: InMemoryClientRepository()));

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, required this.repository});

  final ClientRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Unqualifiable Demo',
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: ClientsScreen(repository: repository),
  );
}
