import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('document')
external JSObject get _document;

@JS('window')
external JSObject get _window;

Future<bool> openUrlOnWeb(String url) async {
  try {
    final anchor =
        _document.callMethod<JSObject>('createElement'.toJS, 'a'.toJS);
    anchor.setProperty('href'.toJS, url.toJS);
    final fileName = Uri.tryParse(url)?.pathSegments.lastOrNull;
    if (fileName != null && fileName.toLowerCase().endsWith('.apk')) {
      anchor.setProperty('download'.toJS, fileName.toJS);
    } else {
      anchor.setProperty('target'.toJS, '_blank'.toJS);
    }
    anchor.setProperty('rel'.toJS, 'noopener noreferrer'.toJS);
    anchor.callMethod<JSAny?>('click'.toJS);
    return true;
  } catch (_) {
    try {
      _window.callMethod<JSAny?>('open'.toJS, url.toJS, '_blank'.toJS);
      return true;
    } catch (_) {
      return false;
    }
  }
}
