// Downloads the static Plus Jakarta Sans TrueType font weights into
// `assets/google_fonts/` so typography renders identically across platforms
// with zero runtime network requests (`GoogleFonts.config.allowRuntimeFetching
// = false`).
//
// Usage (from the project root, once when setting up release assets):
//
//   dart run tool/vendor_fonts.dart

import 'dart:io';
import 'dart:typed_data';

const String _outputDir = 'assets/google_fonts';
const String _baseUrl =
    'https://raw.githubusercontent.com/tokotype/PlusJakartaSans/master/fonts/ttf';

const List<String> _weights = [
  'PlusJakartaSans-Regular.ttf',
  'PlusJakartaSans-Medium.ttf',
  'PlusJakartaSans-SemiBold.ttf',
  'PlusJakartaSans-Bold.ttf',
  'PlusJakartaSans-ExtraBold.ttf',
];

Future<void> main() async {
  final dir = Directory(_outputDir);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  final client = HttpClient();
  try {
    for (final fileName in _weights) {
      final uri = Uri.parse('$_baseUrl/$fileName');
      stdout.writeln('Downloading $fileName...');
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        stderr.writeln(
          'Failed to download $fileName (HTTP ${response.statusCode}).',
        );
        exitCode = 1;
        return;
      }

      final builder = BytesBuilder(copy: false);
      await response.forEach(builder.add);
      final bytes = builder.takeBytes();
      if (!_hasTrueTypeSignature(bytes)) {
        stderr.writeln('$fileName did not contain a valid TrueType header.');
        exitCode = 1;
        return;
      }

      final outFile = File('$_outputDir/$fileName');
      await outFile.writeAsBytes(bytes, flush: true);
      stdout.writeln('  Saved ${outFile.path} (${bytes.length} bytes)');
    }
    stdout.writeln('All Plus Jakarta Sans weights vendored in $_outputDir.');
  } finally {
    client.close();
  }
}

bool _hasTrueTypeSignature(Uint8List bytes) {
  if (bytes.length < 4) return false;
  // Standard TrueType (0x00010000) or OpenType CFF ('OTTO').
  final isTtf =
      bytes[0] == 0x00 && bytes[1] == 0x01 && bytes[2] == 0x00 && bytes[3] == 0x00;
  final isOtf =
      bytes[0] == 0x4F && bytes[1] == 0x54 && bytes[2] == 0x54 && bytes[3] == 0x4F;
  return isTtf || isOtf;
}
