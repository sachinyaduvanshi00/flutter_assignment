abstract final class PathValidator {
  static bool isSafeRelativePath(String path) {
    if (path.isEmpty) {
      return false;
    }

    if (path.startsWith('/') || path.startsWith(r'\')) {
      return false;
    }

    final List<String> segments = path.replaceAll(r'\', '/').split('/');

    return !segments.contains('..') && !segments.contains('.');
  }
}
