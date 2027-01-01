import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Monda manifest weights match the bundled font faces', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final monda =
        manifest.singleWhere((family) => (family as Map)['family'] == 'Monda')
            as Map;
    final weights = {
      for (final face in monda['fonts'] as List)
        (face as Map)['asset'] as String: face['weight'] as int,
    };

    expect(weights, {
      'assets/fonts/Monda-Light.ttf': 300,
      'assets/fonts/Monda-Regular.ttf': 400,
      'assets/fonts/Monda-Bold.ttf': 700,
    });
  });

  test('bundled Inter font maps lowercase i to a visible glyph', () async {
    final font = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
    final data = ByteData.sublistView(font);
    final tableCount = data.getUint16(4, Endian.big);
    final tables = <String, int>{};
    for (var index = 0; index < tableCount; index++) {
      final record = 12 + index * 16;
      final tag = String.fromCharCodes(
        font.buffer.asUint8List(font.offsetInBytes + record, 4),
      );
      tables[tag] = data.getUint32(record + 8, Endian.big);
    }

    final cmapOffset = tables['cmap'];
    final headOffset = tables['head'];
    final glyfOffset = tables['glyf'];
    final locaOffset = tables['loca'];
    expect([
      cmapOffset,
      headOffset,
      glyfOffset,
      locaOffset,
    ], everyElement(isNotNull));

    final cmap = cmapOffset!;
    final head = headOffset!;
    final glyf = glyfOffset!;
    final loca = locaOffset!;
    final encodingCount = data.getUint16(cmap + 2, Endian.big);
    var glyphId = 0;
    for (var index = 0; index < encodingCount; index++) {
      final record = cmap + 4 + index * 8;
      final subtable = cmap + data.getUint32(record + 4, Endian.big);
      if (data.getUint16(subtable, Endian.big) != 4) continue;

      final segmentCount = data.getUint16(subtable + 6, Endian.big) ~/ 2;
      final endCodes = subtable + 14;
      final startCodes = endCodes + segmentCount * 2 + 2;
      final deltas = startCodes + segmentCount * 2;
      final rangeOffsets = deltas + segmentCount * 2;
      for (var segment = 0; segment < segmentCount; segment++) {
        final start = data.getUint16(startCodes + segment * 2, Endian.big);
        final end = data.getUint16(endCodes + segment * 2, Endian.big);
        if (start > 0x69 || end < 0x69) continue;

        final delta = data.getInt16(deltas + segment * 2, Endian.big);
        final rangeOffset = data.getUint16(
          rangeOffsets + segment * 2,
          Endian.big,
        );
        glyphId =
            rangeOffset == 0
                ? (0x69 + delta) & 0xffff
                : (data.getUint16(
                          rangeOffsets +
                              segment * 2 +
                              rangeOffset +
                              (0x69 - start) * 2,
                          Endian.big,
                        ) +
                        delta) &
                    0xffff;
        break;
      }
      if (glyphId != 0) break;
    }

    expect(glyphId, greaterThan(0));
    final isShortLoca = data.getInt16(head + 50, Endian.big) == 0;
    final glyphStart =
        isShortLoca
            ? data.getUint16(loca + glyphId * 2, Endian.big) * 2
            : data.getUint32(loca + glyphId * 4, Endian.big);
    final glyphEnd =
        isShortLoca
            ? data.getUint16(loca + (glyphId + 1) * 2, Endian.big) * 2
            : data.getUint32(loca + (glyphId + 1) * 4, Endian.big);

    expect(glyphEnd, greaterThan(glyphStart));
    expect(data.getInt16(glyf + glyphStart, Endian.big), greaterThan(0));
  });

  test(
    'Google Fonts resolves Inter locally when runtime fetching is disabled',
    () async {
      final wasRuntimeFetchingEnabled = GoogleFonts.config.allowRuntimeFetching;
      GoogleFonts.config.allowRuntimeFetching = false;
      try {
        expect(GoogleFonts.inter().fontFamily, 'Inter_regular');
        await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 10));
      } finally {
        GoogleFonts.config.allowRuntimeFetching = wasRuntimeFetchingEnabled;
      }
    },
  );
}
