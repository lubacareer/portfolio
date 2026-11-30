import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart' show AlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:port/github_repositories.dart';
import 'package:port/main.dart';

void main() {
  testWidgets('Invalid repository name shows fallback and retry recovers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var academicAttempts = 0;
    final client = MockClient((request) async {
      final owner = request.url.pathSegments[1];
      final name = owner == 'lubani'
          ? (++academicAttempts == 1 ? 'invalid/name' : 'RecoveredProject')
          : 'CurrentProject';
      return http.Response(
        jsonEncode([
          {
            'name': name,
            'html_url': 'https://github.com/$owner/$name',
            'fork': false,
          },
        ]),
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      PortfolioApp(
        loadGitHubRepositories: (owner) =>
            loadPublicGitHubRepositories(owner, client: client),
      ),
    );
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();

    expect(find.text('CurrentProject'), findsOneWidget);
    expect(
      find.text('Could not load repositories. Showing saved projects.'),
      findsOneWidget,
    );
    expect(find.text('astro'), findsOneWidget);
    expect(find.text('invalid/name'), findsNothing);

    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(academicAttempts, 2);
    expect(find.text('RecoveredProject'), findsOneWidget);
    expect(find.text('astro'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('Career fallback lists public projects and yields to a retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var careerAttempts = 0;
    final client = MockClient((request) async {
      if (request.url.pathSegments[1] == 'lubani') {
        return http.Response('[]', 200);
      }
      if (++careerAttempts == 1) {
        return http.Response('{"message":"API rate limit exceeded"}', 403);
      }
      return http.Response('[{"name":"RecoveredProject","fork":false}]', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      PortfolioApp(
        loadGitHubRepositories: (owner) =>
            loadPublicGitHubRepositories(owner, client: client),
      ),
    );
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();

    Finder dialogText(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(text),
    );

    const publicRepositories = {
      'arcade1',
      'ccomp',
      'CML',
      'electricity',
      'finance1',
      'HeatEquationSimulator',
      'idlecity',
      'jupiter',
      'mymario',
      'Nasa2',
      'nasaCLPS-releases',
      'PCBGit',
      'portfolio',
      'railsforlocalfirst',
      'sophiabarbelo',
      'spritebury',
      'tarot',
    };
    expect(
      dialogText('lubacareer (${publicRepositories.length})'),
      findsOneWidget,
    );
    for (final name in publicRepositories) {
      expect(dialogText(name), findsOneWidget, reason: name);
    }
    for (final name in ['ast2', 'ExitViolet', 'Mazilon']) {
      expect(dialogText(name), findsNothing, reason: name);
    }

    await tester.tap(dialogText('Retry'));
    await tester.pumpAndSettle();
    expect(careerAttempts, 2);
    expect(dialogText('lubacareer (1)'), findsOneWidget);
    expect(dialogText('RecoveredProject'), findsOneWidget);
    expect(dialogText('mymario'), findsNothing);
    expect(dialogText('Retry'), findsNothing);
  });
}
