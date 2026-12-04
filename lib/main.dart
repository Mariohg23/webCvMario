import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'services/storage_stub.dart'
    if (dart.library.js_interop) 'services/storage_web.dart';

import 'services/url_launcher_stub.dart'
    if (dart.library.js_interop) 'services/url_launcher_web.dart';

void main() {
  runApp(const CvApp());
}

// =========================================================
// MODELOS DE DATOS (Estilo POO tradicional / DTOs)
// =========================================================

class CvData {
  final String name;
  final String role;
  final String location;
  final String email;
  final String linkedin;
  final String github;
  final String summary;
  final List<CvSection> sections;

  CvData({
    required this.name,
    required this.role,
    required this.location,
    required this.email,
    required this.linkedin,
    required this.github,
    required this.summary,
    required this.sections,
  });

  factory CvData.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>;
    final rawSections = json['sections'] as List;

    List<CvSection> parsedSections = [];
    for (var s in rawSections) {
      parsedSections.add(CvSection.fromJson(s as Map<String, dynamic>));
    }

    return CvData(
      name: profile['name'] as String,
      role: profile['role'] as String,
      location: profile['location'] as String,
      email: profile['email'] as String,
      linkedin: profile['linkedin'] as String,
      github: profile['github'] as String,
      summary: profile['summary'] as String,
      sections: parsedSections,
    );
  }
}

class CvSection {
  final String id;
  final String title;
  final List<CvItem> items;

  CvSection({
    required this.id,
    required this.title,
    required this.items,
  });

  factory CvSection.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List;

    List<CvItem> parsedItems = [];
    for (var item in rawItems) {
      parsedItems.add(CvItem.fromJson(item as Map<String, dynamic>));
    }

    return CvSection(
      id: json['id'] as String,
      title: json['title'] as String,
      items: parsedItems,
    );
  }
}

class CvItem {
  final String title;
  final String subtitle;
  final List<String> bullets;

  CvItem({
    required this.title,
    required this.subtitle,
    required this.bullets,
  });

  factory CvItem.fromJson(Map<String, dynamic> json) {
    final rawBullets = json['bullets'] as List;

    List<String> parsedBullets = [];
    for (var b in rawBullets) {
      parsedBullets.add(b.toString());
    }

    return CvItem(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      bullets: parsedBullets,
    );
  }
}

// =========================================================
// APLICACIÓN FLUTTER
// =========================================================

class CvApp extends StatelessWidget {
  const CvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CV Web',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const CvHomePage(),
    );
  }
}

class CvHomePage extends StatefulWidget {
  const CvHomePage({super.key});

  @override
  State<CvHomePage> createState() => _CvHomePageState();
}

class _CvHomePageState extends State<CvHomePage> {
  static const String _storageKey = 'cv_section_order_v1';
  CvData? _cvData;
  List<CvSection> _orderedSections = [];

  @override
  void initState() {
    super.initState();
    _loadCvData();
  }

  Future<void> _loadCvData() async {
    final jsonStr = await rootBundle.loadString('assets/cv_data.json');
    final Map<String, dynamic> decodedJson = jsonDecode(jsonStr);
    final cvData = CvData.fromJson(decodedJson);

    // Creamos una copia modificable de la lista de secciones
    final List<CvSection> sections = List<CvSection>.from(cvData.sections);

    final savedOrderJson = StorageService.getItem(_storageKey);
    if (savedOrderJson != null) {
      try {
        final List decodedIds = jsonDecode(savedOrderJson) as List;
        final List<String> savedIds = decodedIds.cast<String>();

        sections.sort((a, b) {
          final indexA = savedIds.indexOf(a.id);
          final indexB = savedIds.indexOf(b.id);
          if (indexA == -1) return 1;
          if (indexB == -1) return -1;
          return indexA.compareTo(indexB);
        });
      } catch (_) {}
    }

    setState(() {
      _cvData = cvData;
      _orderedSections = sections;
    });
  }

  void _saveCurrentOrder() {
    final List<String> ids = [];
    for (var section in _orderedSections) {
      ids.add(section.id);
    }
    StorageService.setItem(_storageKey, jsonEncode(ids));
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final CvSection item = _orderedSections.removeAt(oldIndex);
      _orderedSections.insert(newIndex, item);
      _saveCurrentOrder();
    });
  }

  void _resetOrder() {
    if (_cvData == null) return;
    setState(() {
      _orderedSections = List<CvSection>.from(_cvData!.sections);
      _saveCurrentOrder();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cvData == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 8, 61),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
                  child: _buildHeader(_cvData!),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Arrastra las secciones para reordenarlas',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _resetOrder,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Restaurar orden'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
                sliver: SliverReorderableList(
                  itemCount: _orderedSections.length,
                  onReorderItem: _onReorder,
                  itemBuilder: (context, index) {
                    final CvSection section = _orderedSections[index];
                    return _buildSectionCard(section, index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(CvData data) {
    return Card(
      elevation: 0,
      color: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              data.role,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _contactChip(Icons.location_on, data.location),
                _contactChip(Icons.email, data.email, url: 'mailto:${data.email}'),
                _contactChip(Icons.code, data.github, url: data.github),
                _contactChip(Icons.work, data.linkedin, url: data.linkedin),
              ],
            ),
            const Divider(color: Colors.white24, height: 32),
            Text(
              data.summary,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: Color(0xFFE2E8F0),
              ),
            ),
            const Divider(color: Colors.white24, height: 32),
            ElevatedButton(onPressed: () => UrlService.openUrl('CV_MarioHernandez_2026.pdf') , child: const Text('Descargar PDF')),
          ],
        ),
      ),
    );
  }

Widget _contactChip(IconData icon, String text, {String? url}) {
  final content = Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: url == null ? const Color(0xFF94A3B8) : const Color.fromARGB(255, 9, 144, 248),
            decoration: url != null ? TextDecoration.underline : null,
            decorationColor: const Color.fromARGB(255, 9, 144, 248),
          ),
        ),
      ),
    ],
  );

  if (url == null) return content;

  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: () => UrlService.openUrl(url),
      child: content,
    ),
  );
}

  Widget _buildSectionCard(CvSection section, int index) {
    return Card(
      key: ValueKey(section.id),
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: const Color.fromARGB(255, 243, 244, 245),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: const Color.fromARGB(255, 31, 148, 232)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: ReorderableDragStartListener(
            index: index,
            child: const MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: Icon(Icons.drag_indicator, color: Colors.grey),
            ),
          ),
          title: Text(
            section.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: Color(0xFF0F172A),
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: section.items.map((item) => _buildItem(item)).toList(),
        ),
      ),
    );
  }

  Widget _buildItem(CvItem item) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15.5,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.subtitle,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.blueGrey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (item.bullets.isNotEmpty) const SizedBox(height: 8),
            ...item.bullets.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Expanded(
                      child: SelectableText(
                        b,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}