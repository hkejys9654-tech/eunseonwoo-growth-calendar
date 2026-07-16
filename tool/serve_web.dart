import 'dart:io';

Future<void> main() async {
  final root = Directory('build/web');
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 4173);
  await for (final request in server) {
    var path = request.uri.path == '/' ? '/index.html' : request.uri.path;
    final file = File(
      '${root.path}${path.replaceAll('/', Platform.pathSeparator)}',
    );
    if (!await file.exists()) {
      path = '/index.html';
    }
    final target = File(
      '${root.path}${path.replaceAll('/', Platform.pathSeparator)}',
    );
    request.response.headers.contentType = _contentType(target.path);
    await request.response.addStream(target.openRead());
    await request.response.close();
  }
}

ContentType _contentType(String path) {
  if (path.endsWith('.html')) return ContentType.html;
  if (path.endsWith('.js')) {
    return ContentType('text', 'javascript', charset: 'utf-8');
  }
  if (path.endsWith('.json')) return ContentType.json;
  if (path.endsWith('.css')) {
    return ContentType('text', 'css', charset: 'utf-8');
  }
  if (path.endsWith('.png')) return ContentType('image', 'png');
  if (path.endsWith('.wasm')) return ContentType('application', 'wasm');
  return ContentType.binary;
}
