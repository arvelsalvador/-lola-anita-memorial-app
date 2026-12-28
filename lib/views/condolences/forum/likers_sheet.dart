import 'package:flutter/material.dart';

class LikersSheet extends StatelessWidget {
  final String targetId;
  final Future<List<String>> Function(String) onFetch;

  const LikersSheet({
    super.key,
    this.targetId = '',
    this.onFetch = _emptyFetch,
  });

  static Future<List<String>> _emptyFetch(String _) async => <String>[];

  static Future<void> show(
    BuildContext context, {
    Future<List<String>> Function()? loadNames,
  }) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => LikersSheet(
      onFetch: loadNames == null ? _emptyFetch : (targetId) => loadNames(),
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: FutureBuilder<List<String>>(
      future: onFetch(targetId),
      builder: (context, snapshot) {
        final names = snapshot.data ?? const <String>[];
        return Padding(
          padding: const EdgeInsets.all(16),
          child: names.isEmpty
              ? const Text('No reactions yet')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: names
                      .map((name) => ListTile(title: Text(name)))
                      .toList(),
                ),
        );
      },
    ),
  );
}
