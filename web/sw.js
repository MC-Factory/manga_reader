// Offline service worker of our own (Flutter no longer ships one).
// tool/build_web.dart fills in VERSION and FILES after every build.
//
// - Install: download every file of this version into its own cache.
// - Activate: delete the caches of older versions and take control.
// - Fetch: answer from the cache; anything not cached yet (for example
//   fonts the engine loads on demand) is fetched once and kept.

const VERSION = '__VERSION__';
const FILES = __FILES__;
const CACHE = `manga-reader-${VERSION}`;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE)
      .then((cache) => cache.addAll(FILES.map((f) => new Request(f, { cache: 'reload' }))))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys
        .filter((k) => k.startsWith('manga-reader-') && k !== CACHE)
        .map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith('http')) return;

  const url = new URL(request.url);
  const page = request.mode === 'navigate' && url.origin === self.location.origin;
  const key = page ? './' : request;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const cached = await cache.match(key, { ignoreSearch: page });
    if (cached) return cached;
    const response = await fetch(request);
    if (response.ok || response.type === 'opaque') {
      cache.put(key, response.clone());
    }
    return response;
  })());
});
