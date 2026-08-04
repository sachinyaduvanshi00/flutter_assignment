import 'package:flutter_assignment/features/simulations/services/byte_range.dart';
import 'package:flutter_assignment/features/simulations/services/byte_range_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ByteRangeParser', () {
    test('parses an explicit byte range', () {
      final ByteRange? range = ByteRangeParser.parse('bytes=10-19', 100);

      expect(range, isNotNull);
      expect(range!.start, 10);
      expect(range.end, 19);
      expect(range.length, 10);
    });

    test('parses an open-ended byte range', () {
      final ByteRange? range = ByteRangeParser.parse('bytes=90-', 100);

      expect(range, isNotNull);
      expect(range!.start, 90);
      expect(range.end, 99);
    });

    test('parses a suffix byte range', () {
      final ByteRange? range = ByteRangeParser.parse('bytes=-10', 100);

      expect(range, isNotNull);
      expect(range!.start, 90);
      expect(range.end, 99);
    });

    test('rejects an invalid byte range', () {
      final ByteRange? range = ByteRangeParser.parse('bytes=150-200', 100);

      expect(range, isNull);
    });

    test('returns null when header is missing', () {
      final ByteRange? range = ByteRangeParser.parse(null, 100);

      expect(range, isNull);
    });
  });
}
