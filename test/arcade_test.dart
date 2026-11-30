import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:port/main.dart';

void main() {
  testWidgets('desktop Games opens Orbit Arcade with two side-by-side games', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    final games = find.text('Games');
    expect(
      tester.getTopLeft(games).dy,
      greaterThan(tester.getTopLeft(find.text('Projects')).dy),
    );
    await tester.tap(games);
    await tester.pumpAndSettle();

    final bellwind = find.text('Bellwind Post');
    final aphelion = find.text('Aphelion Run');
    expect(find.text('Orbit Arcade'), findsOneWidget);
    expect(bellwind, findsOneWidget);
    expect(aphelion, findsOneWidget);
    expect(tester.getTopLeft(bellwind).dy, tester.getTopLeft(aphelion).dy);
    expect(
      find.widgetWithText(FilledButton, 'Play Bellwind Post'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, 'Play Aphelion Run'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(games, findsOneWidget);
    expect(find.text('Orbit Arcade'), findsNothing);
  });

  testWidgets('mobile Games uses a stacked layout and Hebrew RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('עברית'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('משחקים'));
    await tester.pumpAndSettle();

    final bellwind = find.text('Bellwind Post');
    final aphelion = find.text('Aphelion Run');
    final heading = find.text('Orbit Arcade');
    expect(heading, findsOneWidget);
    expect(Directionality.of(tester.element(heading)), TextDirection.rtl);
    expect(
      tester.getTopLeft(aphelion).dy,
      greaterThan(tester.getTopLeft(bellwind).dy),
    );
    expect(find.text('למשחק Bellwind Post'), findsOneWidget);
    expect(find.text('למשחק Aphelion Run'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final throwsOnFailure in [false, true]) {
    final failure = throwsOnFailure
        ? 'throws PlatformException'
        : 'returns false';
    testWidgets('native Play reports failure when launch $failure', (
      tester,
    ) async {
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      final launches = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'launch');
        expect(call.arguments['useWebView'], isFalse);
        launches.add(call.arguments['url'] as String);
        if (launches.length == 1) return true;
        if (throwsOnFailure) throw PlatformException(code: 'LAUNCH_ERROR');
        return false;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await tester.pumpWidget(const PortfolioApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Games'));
      await tester.pumpAndSettle();
      final bellwind = find.text('Play Bellwind Post');
      await tester.ensureVisible(bellwind);
      await tester.tap(bellwind);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      final aphelion = find.text('Play Aphelion Run');
      await tester.ensureVisible(aphelion);
      await tester.tap(aphelion);
      await tester.pumpAndSettle();

      expect(launches, [
        'https://lubacareer.github.io/mymario/games/bellwind-post/',
        'https://lubacareer.github.io/mymario/games/aphelion-run/',
      ]);
      expect(find.text('Orbit Arcade'), findsOneWidget);
      expect(find.text('Could not open Aphelion Run.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, skip: kIsWeb);
  }
}
