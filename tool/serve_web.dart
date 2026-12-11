// Serves build/web on localhost for load-time checks (NFR-02, ADR-065).
//
//   dart run tool/serve_web.dart [--port 8080] [--dir build/web]
//
// Sends the COOP/COEP headers the wasm build needs for SharedArrayBuffer
// and OPFS, gzips text responses when the browser accepts it, and answers
// revalidation with 304 by ETag (`Cache-Control: no-cache`), as a plain
// static host would. Logs one line per request. Local use only: binds to
// the loopback address and makes no outbound requests.
import 'dart:io';

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript',
  'mjs': 'text/javascript',
  'json': 'application/json',
  'wasm': 'application/wasm',
  'css': 'text/css',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'svg': 'image/svg+xml',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
  'mp3': 'audio/mpeg',
  'ogg': 'audio/ogg',
  'wav': 'audio/wav',
  'riv': 'application/octet-stream',
  'bin': 'application/octet-stream',
};

Future<void> main(List<String> args) async {
  String arg(String name, String fallback) {
    final i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : fallback;
  }

  final root = Directory(arg('--dir', 'build/web')).absolute;
  final port = int.parse(arg('--port', '8080'));
  if (!root.existsSync()) {
    stderr.writeln('${root.path} does not exist; build the web app first.');
    exit(1);
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port)
    ..autoCompress = true;
  stdout.writeln('Serving ${root.path} on http://localhost:$port/');
  await for (final req in server) {
    final res = req.response;
    res.headers
      ..set('Cross-Origin-Opener-Policy', 'same-origin')
      ..set('Cross-Origin-Embedder-Policy', 'require-corp')
      ..set('Cross-Origin-Resource-Policy', 'same-origin')
      ..set('Cache-Control', 'no-cache');
    var path = Uri.decodeComponent(req.uri.path);
    if (path.endsWith('/')) path = '${path}index.html';
    final file = File('${root.path}$path');
    if (path.contains('..') || !file.existsSync()) {
      res.statusCode = HttpStatus.notFound;
      res.headers.contentType = ContentType.text;
      res.write('not found');
      stdout.writeln('404 $path');
      await res.close();
      continue;
    }
    final stat = file.statSync();
    final etag =
        '"${stat.size.toRadixString(16)}-'
        '${stat.modified.millisecondsSinceEpoch.toRadixString(16)}"';
    res.headers.set(HttpHeaders.etagHeader, etag);
    if (req.headers.value(HttpHeaders.ifNoneMatchHeader) == etag) {
      res.statusCode = HttpStatus.notModified;
      stdout.writeln('304 $path');
      await res.close();
      continue;
    }
    final ext = path.split('.').last.toLowerCase();
    res.headers.set(
      HttpHeaders.contentTypeHeader,
      _types[ext] ?? 'application/octet-stream',
    );
    stdout.writeln('200 $path ${stat.size}');
    await res.addStream(file.openRead());
    await res.close();
  }
}
