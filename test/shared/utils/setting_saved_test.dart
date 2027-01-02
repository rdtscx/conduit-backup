import 'dart:async';

import 'package:conduit/l10n/app_localizations.dart';
import 'package:conduit/l10n/app_localizations_en.dart';
import 'package:conduit/l10n/conduit_localizations.dart';
import 'package:conduit/shared/theme/app_theme.dart';
import 'package:conduit/shared/theme/tweakcn_themes.dart';
import 'package:conduit/shared/utils/setting_saved.dart';
import 'package:conduit/shared/widgets/advanced_required_state.dart';
import 'package:conduit_core/persistence/preferences_store.dart';
import 'package:conduit_core/ports/key_value_store.dart';
import 'package:conduit_core/services/settings_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a setting the device refuses is told where it was chosen', (
    tester,
  ) async {
    PreferencesStore.debugOverride(
      InMemoryKeyValueStore(),
      writeInterceptor: (_, _, _) async => false,
    );
    addTearDown(PreferencesStore.debugReset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(TweakcnThemes.t3Chat),
          localizationsDelegates: conduitLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AdvancedRequiredState(feature: 'Tools')),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('advanced-required-turn-on')));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().errorMessage), findsOneWidget);
    final app = ProviderScope.containerOf(
      tester.element(find.byType(AdvancedRequiredState)),
    );
    expect(app.read(appSettingsProvider).advancedFeaturesEnabled, isFalse);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  for (final closes in [false, true]) {
    testWidgets('a setting the device did not store is told '
        '${closes ? 'on the page once its sheet is gone' : 'over its sheet'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: conduitLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // A page's sheets are on the page's own navigator.
          home: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const Scaffold()),
          ),
        ),
      );
      final stored = Completer<void>();
      late BuildContext sheet;
      unawaited(
        showModalBottomSheet<void>(
          context: tester.element(find.byType(Scaffold)),
          isScrollControlled: true,
          builder: (context) {
            sheet = context;
            return const SizedBox(height: 500, width: double.infinity);
          },
        ),
      );
      await tester.pumpAndSettle();
      final saved = settingSaved(sheet, stored.future);
      if (closes) {
        Navigator.of(sheet).pop();
        await tester.pumpAndSettle();
      }
      stored.completeError(StateError('full'));
      expect(await saved, isFalse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      final words = AppLocalizations.of(tester.element(find.byType(Scaffold)))!
          .errorMessage;
      expect(find.text(words).hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
