import 'dart:async';
import '../services/academy_locale.dart';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Real browser-backed preview for HTML, CSS, and JavaScript projects.
class LiveWebPreview extends StatefulWidget {
  const LiveWebPreview({super.key, required this.source});

  final String source;

  @override
  State<LiveWebPreview> createState() => _LiveWebPreviewState();
}

class _LiveWebPreviewState extends State<LiveWebPreview> {
  late final WebViewController _controller;
  Timer? _updateTimer;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _controller.setBackgroundColor(const Color(0xFFF7FBF8));
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (!mounted || error.isForMainFrame != true) return;
            setState(() {
              _loading = false;
              _error = error.description;
            });
          },
          onNavigationRequest: (request) {
            final url = request.url;
            // Keep the preview inside the app; block top-level external navigation.
            if (url.startsWith('about:') ||
                url.startsWith('data:')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );
      await _loadDocument();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  @override
  void didUpdateWidget(covariant LiveWebPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source == widget.source) return;
    _updateTimer?.cancel();
    // A short debounce prevents a full browser navigation for every key event
    // while keeping the rendered project responsive as the learner types.
    _updateTimer = Timer(const Duration(milliseconds: 140), _loadDocument);
  }

  Future<void> _loadDocument() async {
    try {
      if (mounted) {
        setState(() {
          _loading = true;
          _error = null;
        });
      }
      await _controller.loadHtmlString(_documentFor(widget.source));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  String _documentFor(String source) {
    final trimmed = source.trim();
    final isFullDocument = RegExp(
      r'<\s*(?:!doctype\s+html|html)(?:\s|>)',
      caseSensitive: false,
    ).hasMatch(trimmed);
    const policy = '<meta http-equiv="Content-Security-Policy" content="default-src \'none\'; img-src data: blob:; media-src data: blob:; style-src \'unsafe-inline\'; script-src \'unsafe-inline\'; font-src data:; connect-src \'none\'; frame-src \'none\'; object-src \'none\'; form-action \'none\'; base-uri \'none\'">';
    if (isFullDocument) {
      if (RegExp(r'<head\b[^>]*>', caseSensitive: false).hasMatch(source)) {
        return source.replaceFirstMapped(
          RegExp(r'<head\b[^>]*>', caseSensitive: false),
          (match) => '${match.group(0)}$policy',
        );
      }
      return source.replaceFirstMapped(
        RegExp(r'<html\b[^>]*>', caseSensitive: false),
        (match) => '${match.group(0)}<head>$policy</head>',
      );
    }

    return '''
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  $policy
  <style>
    * { box-sizing: border-box; }
    html, body { min-height: 100%; }
    body {
      margin: 0;
      padding: 14px;
      background: #f7fbf8;
      color: #173b30;
      font-family: system-ui, -apple-system, sans-serif;
      overflow-wrap: anywhere;
    }
    img, video, iframe { max-width: 100%; }
    button, input, select, textarea { max-width: 100%; }
  </style>
</head>
<body>
$source
</body>
</html>
''';
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          const IgnorePointer(
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        if (_error != null)
          ColoredBox(
            color: const Color(0xFFF7FBF8),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  academyEnglish.value ? 'Preview update failed: $_error' : 'تعذّر تحديث المعاينة: $_error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.redAccent),
                ),
              ),
            ),
          ),
      ],
    );
  }
}


/// Lightweight markup renderer used by widget-test fallback previews.
/// Production HTML/CSS/JavaScript preview remains backed by Android WebView.
class SafeHtmlPreview extends StatelessWidget {
  const SafeHtmlPreview({super.key, required this.source});
  final String source;

  @override
  Widget build(BuildContext context) {
    final matches = RegExp(
      r'<(h1|h2|h3|p|button|li)\b[^>]*>(.*?)</\1\s*>|<br\s*/?>',
      caseSensitive: false,
      dotAll: true,
    ).allMatches(source);
    final children = <Widget>[];
    for (final match in matches) {
      final tag = (match.group(1) ?? 'br').toLowerCase();
      final value = (match.group(2) ?? '')
          .replaceAll(RegExp(r'<[^>]*>'), '')
          .replaceAll('&amp;', '&').replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>').replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'");
      if (tag == 'br') {
        children.add(const SizedBox(height: 8));
      } else if (tag == 'button') {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: FilledButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(academyEnglish.value ? 'Tapped: $value' : 'تم الضغط على: $value')),
            ),
            child: Text(value.isEmpty ? (academyEnglish.value ? 'Button' : 'زر') : value),
          ),
        ));
      } else {
        final style = tag == 'h1'
            ? const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF173B30))
            : tag == 'h2' || tag == 'h3'
                ? const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF087F5B))
                : const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF52645C));
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(value, style: style),
        ));
      }
    }
    if (children.isEmpty && source.trim().isNotEmpty) {
      children.add(SelectableText(source, textDirection: TextDirection.ltr));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
