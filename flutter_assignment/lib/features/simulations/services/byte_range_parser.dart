import 'byte_range.dart';

abstract final class ByteRangeParser {
  static ByteRange? parse(String? rangeHeader, int fileLength) {
    if (rangeHeader == null ||
        !rangeHeader.startsWith('bytes=') ||
        fileLength <= 0) {
      return null;
    }

    final Match? match = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(rangeHeader);

    if (match == null) {
      return null;
    }

    final String startValue = match.group(1) ?? '';
    final String endValue = match.group(2) ?? '';

    int start;
    int end;

    if (startValue.isEmpty) {
      final int suffixLength = int.tryParse(endValue) ?? 0;

      if (suffixLength <= 0) {
        return null;
      }

      start = fileLength - suffixLength;

      if (start < 0) {
        start = 0;
      }

      end = fileLength - 1;
    } else {
      start = int.tryParse(startValue) ?? -1;

      end = endValue.isEmpty ? fileLength - 1 : int.tryParse(endValue) ?? -1;
    }

    if (start < 0 || start >= fileLength || end < start) {
      return null;
    }

    if (end >= fileLength) {
      end = fileLength - 1;
    }

    return ByteRange(start: start, end: end);
  }
}
