// Starts Flutter without Flutter's own service worker: web/sw.js is
// the one that keeps the app offline (registered in index.html).
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load();
