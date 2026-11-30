import 'package:flutter/widgets.dart';

class ArcadeFrame extends StatelessWidget {
  const ArcadeFrame({super.key, required this.url, required this.title});

  final Uri url;
  final String title;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
