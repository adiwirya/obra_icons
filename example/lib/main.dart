import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:obra_icons/obra_icons.dart';

void main() => runApp(const GalleryApp());

/// Root widget of the Obra Icons example gallery.
class GalleryApp extends StatelessWidget {
  /// Creates the gallery app.
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Obra Icons',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const GalleryPage(),
    );
  }
}

/// Searchable grid of every icon in the package.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    // Iterate ObraIcons.all and recover each original name with nameOf — a
    // demo of the reverse lookup. (For name-keyed iteration you can also walk
    // ObraIcons.byName directly.)
    final icons = ObraIcons.all
        .where((icon) => ObraIcons.nameOf(icon)!.contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Obra Icons (${ObraIcons.all.length})'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search icons…',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 110,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.85,
        ),
        itemCount: icons.length,
        itemBuilder: (context, i) {
          final icon = icons[i];
          final name = ObraIcons.nameOf(icon)!;
          // Reserved-word names need the `icon_` constant prefix; reservedRemap
          // saves hard-coding those cases.
          final constName =
              ObraIcons.reservedRemap[name] ?? name.replaceAll('-', '_');
          return InkWell(
            onTap: () {
              unawaited(
                Clipboard.setData(ClipboardData(text: 'ObraIcons.$constName')),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Copied ObraIcons.$constName'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, semanticLabel: name),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    name,
                    style: const TextStyle(fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
