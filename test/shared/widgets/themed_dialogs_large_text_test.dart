import 'package:conduit/shared/theme/app_theme.dart';
import 'package:conduit/shared/theme/tweakcn_themes.dart';
import 'package:conduit/shared/widgets/themed_dialogs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final size in const [Size(402, 874), Size(667, 375)]) {
    for (final asksForText in [false, true]) {
      testWidgets(
        'at the largest text a dialog that asks '
        '${asksForText ? 'for a line of text' : 'a long question'} shows all '
        'its words, clear of its buttons, in ${size.width} x ${size.height}',
        (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = size;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = 3.1;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(TweakcnThemes.t3Chat),
              home: const Scaffold(),
            ),
          );
          final page = tester.element(find.byType(Scaffold));
          final title = 'Rename the list of plants in the greenhouse';
          final message = [for (var i = 0; i < 12; i++) 'Bed $i goes with it']
              .join('. ');
          final answer = asksForText
              ? ThemedDialogs.promptTextInput(
                  page,
                  title: title,
                  hintText: 'Name of the list of plants',
                  cancelText: 'Keep the name',
                  confirmText: 'Rename it',
                )
              : ThemedDialogs.confirm(
                  page,
                  title: title,
                  message: message,
                  cancelText: 'Keep the list',
                  confirmText: 'Rename it',
                );
          await tester.pumpAndSettle();
          if (asksForText) {
            tester.view.viewInsets = FakeViewPadding(
              bottom: size.height > 500 ? 336 : 200,
            );
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(TextField), 'Herbs');
            await tester.pumpAndSettle();
            expect(tester.testTextInput.isVisible, isTrue);
          }
          expect(tester.takeException(), isNull);

          final scroll = find
              .descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(Scrollable),
              )
              .first;
          final view = tester.getRect(scroll);
          final words = asksForText
              ? find.byType(EditableText)
              : find.text(message);
          final ok = find.text('Rename it');
          Future<void> scrolled(bool Function() there) async {
            for (var i = 0; i < 60 && !there(); i++) {
              await tester.dragFrom(
                Offset(view.center.dx, view.bottom - 10),
                const Offset(0, -60),
              );
              await tester.pumpAndSettle();
            }
            expect(there(), isTrue);
            expect(tester.takeException(), isNull);
          }

          expect(tester.getTopLeft(find.text(title)).dy, lessThan(view.bottom));
          await scrolled(() => tester.getRect(words).bottom <= view.bottom + 1);
          expect(
            tester.getRect(words).bottom,
            lessThanOrEqualTo(tester.getRect(ok).top),
          );
          await scrolled(() => ok.hitTestable().evaluate().isNotEmpty);
          await tester.tap(ok);
          await tester.pumpAndSettle();
          expect(await answer, asksForText ? 'Herbs' : true);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );
    }
  }

  testWidgets(
    'at the largest text a dialog keeps what is typed, and the keyboard, as '
    'the phone is turned',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 3.1;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(TweakcnThemes.t3Chat),
          home: const Scaffold(),
        ),
      );
      showDialog<void>(
        context: tester.element(find.byType(Scaffold)),
        builder: (context) => ThemedDialogs.buildBase(
          context: context,
          title: 'Attach a page',
          content: const TextField(),
          actions: [TextButton(onPressed: () {}, child: const Text('Attach'))],
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'example.com');
      for (final size in const [Size(667, 375), Size(402, 874)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(find.text('example.com'), findsOneWidget, reason: '$size');
        expect(tester.testTextInput.isVisible, isTrue, reason: '$size');
      }
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
