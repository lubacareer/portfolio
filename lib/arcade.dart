import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:url_launcher/url_launcher.dart';

import 'arcade_frame.dart';

const _arcadeUrl = 'https://lubacareer.github.io/mymario/';

class _ArcadeGame {
  const _ArcadeGame({
    required this.title,
    required this.slug,
    required this.artFile,
    required this.description,
    this.artFit = BoxFit.cover,
  });

  final String title;
  final String slug;
  final String artFile;
  final ({String english, String hebrew}) description;
  final BoxFit artFit;

  Uri get url => Uri.parse('${_arcadeUrl}games/$slug/');
  String get artUrl => '${_arcadeUrl}art/$artFile';
}

const _games = [
  _ArcadeGame(
    title: 'Bellwind Post',
    slug: 'bellwind-post',
    artFile: 'couriers.webp',
    artFit: BoxFit.contain,
    description: (
      english: 'Deliver mail across sky islands and unlock the Cloud Carnival.',
      hebrew: 'העבירו דואר בין איים בשמיים ופתחו את מסלול Cloud Carnival.',
    ),
  ),
  _ArcadeGame(
    title: 'Aphelion Run',
    slug: 'aphelion-run',
    artFile: 'aphelion-run.webp',
    description: (
      english: 'Pilot a starship across gaps in three orbital race courses.',
      hebrew: 'הטיסו חללית מעל פערים בשלושה מסלולי מרוץ בחלל.',
    ),
  ),
];

String _text(bool isHebrew, String english, String hebrew) =>
    isHebrew ? hebrew : english;

TextDirection _direction(bool isHebrew) =>
    isHebrew ? TextDirection.rtl : TextDirection.ltr;

Widget _backButton(BuildContext context, bool isHebrew) => IconButton(
  tooltip: _text(isHebrew, 'Back', 'חזרה'),
  onPressed: () => Navigator.of(context).pop(),
  icon: const BackButtonIcon(),
);

Future<void> _openGame(
  BuildContext context,
  _ArcadeGame game,
  bool isHebrew,
) async {
  bool opened;
  try {
    opened = await launchUrl(
      game.url,
      mode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } on PlatformException {
    opened = false;
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _text(
            isHebrew,
            'Could not open ${game.title}.',
            'לא ניתן לפתוח את ${game.title}.',
          ),
        ),
      ),
    );
  }
}

class ArcadePage extends StatelessWidget {
  const ArcadePage({super.key, required this.isHebrew});

  final bool isHebrew;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: _direction(isHebrew),
    child: Scaffold(
      appBar: AppBar(
        leading: _backButton(context, isHebrew),
        title: const Text('Orbit Arcade'),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 20.0;
                  final width = constraints.maxWidth;
                  final cardWidth = width >= 680 ? (width - gap) / 2 : width;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final game in _games)
                        SizedBox(
                          width: cardWidth,
                          child: _GameCard(
                            game: game,
                            isHebrew: isHebrew,
                            onPlay: () {
                              if (kIsWeb) {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => _ArcadePlayer(
                                      game: game,
                                      isHebrew: isHebrew,
                                    ),
                                  ),
                                );
                              } else {
                                _openGame(context, game, isHebrew);
                              }
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.game,
    required this.isHebrew,
    required this.onPlay,
  });

  final _ArcadeGame game;
  final bool isHebrew;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.surface, colors.secondaryContainer],
                ),
              ),
              child: Image.network(
                game.artUrl,
                fit: game.artFit,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.sports_esports_outlined, size: 42),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(game.title, style: theme.textTheme.headlineSmall),
                ),
                const SizedBox(height: 8),
                Text(
                  _text(
                    isHebrew,
                    game.description.english,
                    game.description.hebrew,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: onPlay,
                  child: Text(
                    _text(
                      isHebrew,
                      'Play ${game.title}',
                      'למשחק ${game.title}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcadePlayer extends StatelessWidget {
  const _ArcadePlayer({required this.game, required this.isHebrew});

  final _ArcadeGame game;
  final bool isHebrew;

  @override
  Widget build(BuildContext context) {
    final openLabel = _text(isHebrew, 'Open in new tab', 'פתיחה בלשונית חדשה');
    return Directionality(
      textDirection: _direction(isHebrew),
      child: Scaffold(
        appBar: AppBar(
          leading: _backButton(context, isHebrew),
          title: Text(game.title),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: TextButton.icon(
                onPressed: () => _openGame(context, game, isHebrew),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(openLabel),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: ArcadeFrame(url: game.url, title: game.title),
        ),
      ),
    );
  }
}
