import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class ArcadeFrame extends StatelessWidget {
  const ArcadeFrame({super.key, required this.url, required this.title});

  final Uri url;
  final String title;

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame.title = title;
      frame.setAttribute('sandbox', 'allow-scripts allow-same-origin');
      frame.allow = 'autoplay';
      frame.referrerPolicy = 'strict-origin-when-cross-origin';
      frame.style
        ..display = 'block'
        ..width = '100%'
        ..height = '100%'
        ..border = '0';
      frame.src = url.toString();
    },
  );
}
