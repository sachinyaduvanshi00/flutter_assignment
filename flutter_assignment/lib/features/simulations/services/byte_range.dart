class ByteRange {
  const ByteRange({required this.start, required this.end});

  final int start;
  final int end;

  int get length => end - start + 1;
}
