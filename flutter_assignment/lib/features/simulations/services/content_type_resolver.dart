abstract final class ContentTypeResolver {
  static String resolve(String filePath) {
    final String extension = filePath.contains('.')
        ? filePath.substring(filePath.lastIndexOf('.') + 1).toLowerCase()
        : '';

    switch (extension) {
      case 'html':
      case 'htm':
        return 'text/html; charset=utf-8';

      case 'js':
      case 'mjs':
        return 'text/javascript; charset=utf-8';

      case 'css':
        return 'text/css; charset=utf-8';

      case 'json':
        return 'application/json; charset=utf-8';

      case 'svg':
        return 'image/svg+xml';

      case 'png':
        return 'image/png';

      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';

      case 'webp':
        return 'image/webp';

      case 'gif':
        return 'image/gif';

      case 'mp3':
        return 'audio/mpeg';

      case 'wav':
        return 'audio/wav';

      case 'glb':
        return 'model/gltf-binary';

      case 'gltf':
        return 'model/gltf+json';

      case 'wasm':
        return 'application/wasm';

      case 'woff':
        return 'font/woff';

      case 'woff2':
        return 'font/woff2';

      default:
        return 'application/octet-stream';
    }
  }
}
