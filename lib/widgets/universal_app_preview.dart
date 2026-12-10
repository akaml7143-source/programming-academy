import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Renders the Academy's language-neutral app-preview schema inside the phone.
/// This is a UI preview contract, not an execution engine for the source language.
class UniversalAppPreview extends StatefulWidget {
  const UniversalAppPreview({super.key, required this.source});
  final String source;

  @override
  State<UniversalAppPreview> createState() => _UniversalAppPreviewState();
}

class _UniversalAppPreviewState extends State<UniversalAppPreview> {
  String? _lastAction;
  int _nodeCount = 0;

  Color _color(Object? value, {Color fallback = const Color(0xFFF5F7F6)}) {
    if (value is! String) return fallback;
    final raw = value.trim().replaceFirst('#', '');
    if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').hasMatch(raw)) return fallback;
    return Color(int.parse(raw.length == 6 ? 'FF$raw' : raw, radix: 16));
  }

  double _number(Object? value, double fallback, {double min = 0, double max = 500}) {
    final number = value is num ? value.toDouble() : fallback;
    if (!number.isFinite) return fallback;
    return number.clamp(min, max).toDouble();
  }

  List<dynamic> _children(Map<String, dynamic> node) {
    final value = node['children'];
    if (value is! List) return const [];
    return value.take(40).toList(growable: false);
  }

  TextAlign _textAlign(Object? value) => switch (value) {
        'left' => TextAlign.left,
        'right' => TextAlign.right,
        'start' => TextAlign.start,
        'end' => TextAlign.end,
        _ => TextAlign.center,
      };

  Widget _error(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.deepOrange, size: 32),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ]),
        ),
      );

  Widget _node(Object? value, int depth) {
    if (depth > 12 || ++_nodeCount > 160 || value is! Map) {
      return _error('عنصر واجهة غير صالح أو تجاوز حدود المعاينة.');
    }
    final node = Map<String, dynamic>.from(value);
    final type = (node['type'] ?? '').toString().toLowerCase();
    final children = _children(node);
    switch (type) {
      case 'text':
        final rawText = (node['text'] ?? '').toString();
        final displayText = rawText.length > 2000 ? rawText.substring(0, 2000) : rawText;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: _number(node['margin'], 4, max: 32)),
          child: Text(
            displayText,
            textAlign: _textAlign(node['align']),
            style: TextStyle(
              fontSize: _number(node['size'], 16, min: 9, max: 42),
              color: _color(node['color'], fallback: const Color(0xFF26352E)),
              fontWeight: node['bold'] == true ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      case 'button':
        final label = (node['text'] ?? 'Button').toString();
        final action = (node['action'] ?? label).toString();
        final variant = (node['variant'] ?? 'primary').toString();
        final button = variant == 'outlined'
            ? OutlinedButton(onPressed: () => setState(() => _lastAction = action), child: Text(label))
            : FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _color(node['color'], fallback: const Color(0xFF087F5B)),
                  foregroundColor: _color(node['textColor'], fallback: Colors.white),
                ),
                onPressed: () => setState(() => _lastAction = action),
                child: Text(label),
              );
        return SizedBox(
          width: double.infinity,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: button),
        );
      case 'input':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: TextField(
            decoration: InputDecoration(
              labelText: (node['label'] ?? 'Input').toString(),
              hintText: (node['placeholder'] ?? '').toString(),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        );
      case 'column':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: _number(node['spacing'], 12, max: 48)),
              _node(children[i], depth + 1),
            ],
          ],
        );
      case 'row':
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _number(node['spacing'], 8, max: 40),
          runSpacing: _number(node['spacing'], 8, max: 40),
          children: [for (final child in children) _node(child, depth + 1)],
        );
      case 'card':
      case 'container':
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(_number(node['padding'], 14, max: 40)),
          decoration: BoxDecoration(
            color: _color(node['background'], fallback: Colors.white),
            borderRadius: BorderRadius.circular(_number(node['radius'], 16, max: 40)),
            border: Border.all(color: const Color(0x14000000)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final child in children) _node(child, depth + 1)],
          ),
        );
      case 'spacer':
        return SizedBox(height: _number(node['height'], 16, max: 120));
      case 'divider':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Divider(height: 1),
        );
      case 'icon':
        final icons = <String, IconData>{
          'home': Icons.home_rounded,
          'person': Icons.person_rounded,
          'mail': Icons.mail_outline_rounded,
          'lock': Icons.lock_outline_rounded,
          'settings': Icons.settings_rounded,
          'search': Icons.search_rounded,
          'favorite': Icons.favorite_rounded,
          'star': Icons.star_rounded,
          'check': Icons.check_circle_rounded,
          'phone': Icons.phone_rounded,
        };
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Icon(
            icons[(node['name'] ?? '').toString()] ?? Icons.widgets_rounded,
            size: _number(node['size'], 32, min: 12, max: 72),
            color: _color(node['color'], fallback: const Color(0xFF087F5B)),
          ),
        );
      default:
        return _error('نوع عنصر الواجهة غير مدعوم: $type');
    }
  }

  @override
  Widget build(BuildContext context) {
    _nodeCount = 0;
    if (widget.source.length > 60000) return _error('ملف معاينة الواجهة أكبر من الحد المسموح.');
    Object? decoded;
    try {
      decoded = jsonDecode(widget.source);
    } catch (error) {
      return _error('ملف app.preview.json غير صالح: $error');
    }
    if (decoded is! Map || decoded['body'] == null) {
      return _error('أضف الحقل body إلى مخطط الواجهة حتى تظهر داخل الهاتف.');
    }
    final config = Map<String, dynamic>.from(decoded);
    final title = (config['title'] ?? 'My App').toString();
    final direction = config['direction'] == 'ltr' ? TextDirection.ltr : TextDirection.rtl;
    return Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: _color(config['background'], fallback: const Color(0xFFF5F7F6)),
        child: SafeArea(
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0x14000000))),
              ),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF20372D)),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: _node(config['body'], 0),
              ),
            ),
            if (_lastAction != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                color: Colors.white,
                child: Text(
                  'تم الضغط على: $_lastAction',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF087F5B)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
