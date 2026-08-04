import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_app/core/l10n/app_localizations.dart';
import 'package:movie_app/features/shell/main_shell.dart';

class _Page extends StatelessWidget {
  const _Page(this.label, {this.keyValue});

  final String label;
  final String? keyValue;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(label, key: keyValue != null ? Key(keyValue!) : null),
    );
  }
}

void main() {
  late GoRouter router;

  setUp(() {
    router = GoRouter(
      initialLocation: '/shell/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/shell/home',
                  builder: (_, _) => const _Page('HOME', keyValue: 'page-home'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/shell/lists',
                  builder: (_, _) => const _Page('LISTS', keyValue: 'page-lists'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/shell/profile',
                  builder: (_, _) => const _Page('PROFILE', keyValue: 'page-profile'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('es'),
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('back desde Mis Listas vuelve a Explorar y no cierra la app',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('HOME'), findsOneWidget);

    await tester.tap(find.text('Mis listas'));
    await tester.pumpAndSettle();
    expect(find.text('LISTS'), findsOneWidget);

    final handled = await WidgetsBinding.instance.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue, reason: 'el back debe quedar manejado por la app');
    expect(find.text('HOME'), findsOneWidget, reason: 'debe volver a Explorar');
    expect(find.text('LISTS'), findsNothing);
  });

  testWidgets('back desde Perfil vuelve a Explorar y no cierra la app',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsOneWidget);

    final handled = await WidgetsBinding.instance.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue, reason: 'el back debe quedar manejado por la app');
    expect(find.text('HOME'), findsOneWidget, reason: 'debe volver a Explorar');
    expect(find.text('PROFILE'), findsNothing);
  });

  testWidgets('back desde Explorar sí cierra la app (comportamiento esperado)',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('HOME'), findsOneWidget);

    final handled = await WidgetsBinding.instance.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue);
  });
}
