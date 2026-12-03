import 'dart:convert';
import 'dart:io';

void main () {
  final jsonFile = File('assets/cv_data.json');
  if(!jsonFile.existsSync()) {
    stderr.writeln('Error: No se encuentra assets/cv_data.json');
    exit(1);
  }

  final Map<String, dynamic> data = jsonDecode(jsonFile.readAsStringSync());
  final Map<String, dynamic> meta = data['meta'] as Map<String, dynamic>;
  final Map<String, dynamic> profile = data['profile'] as Map<String, dynamic>;

  final String title = meta['title'] as String;
  final String description = meta['description'] as String;
  final String athorName = profile['name'] as String;

  final indexFile = File('web/index.html');
  if (indexFile.existsSync()) {
    String html = indexFile.readAsStringSync();

    html = html.replaceAll(
      RegExp(r'<title>.*?</title>', dotAll: true),
      '<title>$title</title>'
      );

    html.replaceAll(
      RegExp(r'<meta name="description" content=".*?"\s*/?>'),
       '<meta name="description" content="$description">'
      );

      indexFile.writeAsStringSync(html);
      stdout.writeln('web/index.html actualizado con título: $title');
  }

  final manifestFile = File('web/mainfest.json');
  if (manifestFile.existsSync()) {
    final Map<String, dynamic> manifest = jsonDecode(manifestFile.readAsStringSync());
    manifest['name'] = title;
    manifest['short_name'] = athorName;
    manifest['description'] = description;

    const encoder = JsonEncoder.withIndent('  ');
    manifestFile.writeAsStringSync(encoder.convert(manifest));
    stdout.writeln('web/manifest.json actualizado correctamente.');
  }
}