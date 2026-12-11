// Builds the offline city list used for manual location selection.
//
// Usage: dart run tool/build_cities.dart
//
// Source: GeoNames (https://www.geonames.org), CC BY 4.0
//   * cities15000.zip        – places with population ≥ 15,000
//   * admin1CodesASCII.txt   – state / province names
//   * countryInfo.txt        – country names
//
// Output: assets/data/cities.tsv
//   name \t asciiName \t region \t countryCode \t countryName \t lat \t lng \t timezone \t population
// Each row keeps the IANA timezone so prayer times for a manually chosen city
// are shown in that city's local time.
import 'dart:io';

const _base = 'https://download.geonames.org/export/dump';

Future<void> main() async {
  final cache = Directory('build/geonames')..createSync(recursive: true);
  final client = HttpClient();
  try {
    Future<File> fetch(String name) async {
      final f = File('${cache.path}/$name');
      if (!f.existsSync()) {
        stdout.writeln('Downloading $name…');
        final res = await (await client.getUrl(Uri.parse('$_base/$name'))).close();
        if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode} for $name');
        await res.pipe(f.openWrite());
      }
      return f;
    }

    final zip = await fetch('cities15000.zip');
    final txt = File('${cache.path}/cities15000.txt');
    if (!txt.existsSync()) {
      final r = await Process.run('unzip', ['-o', zip.path, '-d', cache.path]);
      if (r.exitCode != 0) throw StateError('unzip failed: ${r.stderr}');
    }

    final admin1 = <String, String>{};
    for (final l in (await fetch('admin1CodesASCII.txt')).readAsLinesSync()) {
      final p = l.split('\t');
      if (p.length >= 2) admin1[p[0]] = p[1];
    }
    final countries = <String, String>{};
    for (final l in (await fetch('countryInfo.txt')).readAsLinesSync()) {
      if (l.startsWith('#')) continue;
      final p = l.split('\t');
      if (p.length > 4) countries[p[0]] = p[4];
    }

    String clean(String s) => s.replaceAll('\t', ' ').trim();
    final rows = <(int, String)>[];
    for (final l in txt.readAsLinesSync()) {
      final p = l.split('\t');
      if (p.length < 18) continue;
      final cc = p[8];
      final tz = p[17];
      final pop = int.tryParse(p[14]) ?? 0;
      if (tz.isEmpty) continue;
      final lat = double.parse(p[4]).toStringAsFixed(4);
      final lng = double.parse(p[5]).toStringAsFixed(4);
      final region = admin1['$cc.${p[10]}'] ?? '';
      rows.add((
        pop,
        [clean(p[1]), clean(p[2]), clean(region), cc, clean(countries[cc] ?? cc), lat, lng, tz, '$pop'].join('\t'),
      ));
    }
    // Most populous first, so search results surface the expected city.
    rows.sort((a, b) => b.$1.compareTo(a.$1));
    final out = File('assets/data/cities.tsv')..createSync(recursive: true);
    out.writeAsStringSync(
      '# GeoNames cities15000 (CC BY 4.0) – https://www.geonames.org\n'
      '${rows.map((r) => r.$2).join('\n')}\n',
    );
    stdout.writeln('Wrote ${rows.length} cities to ${out.path} (${(out.lengthSync() / 1024).round()} KB)');
  } finally {
    client.close();
  }
}
