import 'dart:io';

import 'byte_range.dart';
import 'byte_range_parser.dart';
import 'content_type_resolver.dart';
import 'path_validator.dart';

class LocalSimulationServer {
  HttpServer? _server;
  Directory? _rootDirectory;

  Future<Uri> start({required Directory rootDirectory}) async {
    if (_server != null) {
      return _buildBaseUri(_server!);
    }

    _rootDirectory = rootDirectory;

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    _server!.listen(_handleRequest, onError: (_) {});

    return _buildBaseUri(_server!);
  }

  Uri _buildBaseUri(HttpServer server) {
    return Uri.parse(
      'http://${InternetAddress.loopbackIPv4.address}:'
      '${server.port}/',
    );
  }

  Future<void> stop() async {
    await _server?.close(force: true);

    _server = null;
    _rootDirectory = null;
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      final Directory? rootDirectory = _rootDirectory;

      if (rootDirectory == null) {
        await _sendError(request, HttpStatus.internalServerError);
        return;
      }

      final String relativePath = Uri.decodeComponent(
        request.uri.pathSegments.join('/'),
      );

      if (!PathValidator.isSafeRelativePath(relativePath)) {
        await _sendError(request, HttpStatus.notFound);
        return;
      }

      final File requestedFile = File('${rootDirectory.path}/$relativePath');

      if (!await requestedFile.exists()) {
        await _sendError(request, HttpStatus.notFound);
        return;
      }

      await _sendFile(
        request: request,
        file: requestedFile,
        relativePath: relativePath,
      );
    } catch (_) {
      await _sendError(request, HttpStatus.internalServerError);
    }
  }

  Future<void> _sendFile({
    required HttpRequest request,
    required File file,
    required String relativePath,
  }) async {
    final int fileLength = await file.length();

    final ByteRange? requestedRange = ByteRangeParser.parse(
      request.headers.value(HttpHeaders.rangeHeader),
      fileLength,
    );

    request.response.headers.set(
      HttpHeaders.contentTypeHeader,
      ContentTypeResolver.resolve(relativePath),
    );

    request.response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');

    request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');

    if (requestedRange == null) {
      request.response.contentLength = fileLength;

      await request.response.addStream(file.openRead());
    } else {
      request.response.statusCode = HttpStatus.partialContent;

      request.response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes ${requestedRange.start}-'
        '${requestedRange.end}/$fileLength',
      );

      request.response.contentLength = requestedRange.length;

      await request.response.addStream(
        file.openRead(requestedRange.start, requestedRange.end + 1),
      );
    }

    await request.response.close();
  }

  Future<void> _sendError(HttpRequest request, int statusCode) async {
    request.response.statusCode = statusCode;
    await request.response.close();
  }
}
