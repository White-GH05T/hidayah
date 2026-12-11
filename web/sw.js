/* Hidayah service worker: offline app shell, offline Quran and Hadith data,
 * and notification taps.
 *
 * `tool/web/finalize_build.dart` replaces the two placeholders below after
 * `flutter build web`, with a hash of the build and the list of files to
 * precache. Each deploy therefore gets a fresh cache and old caches are
 * removed on activation.
 */
const BUILD = '__HIDAYAH_BUILD__';
const PRECACHE = __HIDAYAH_PRECACHE__;

const CACHE = `hidayah-${BUILD}`;
const FONT_CACHE = 'hidayah-fonts';

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE)
      .then((cache) => cache.addAll(PRECACHE.map((url) => new Request(url, { cache: 'reload' }))))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith('hidayah-') && key !== CACHE && key !== FONT_CACHE) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  // Media elements ask for byte ranges; let the network answer those.
  if (request.headers.has('range')) return;
  const url = new URL(request.url);

  // Fallback fonts Flutter fetches for characters the bundled fonts lack.
  if (url.hostname === 'fonts.gstatic.com') {
    event.respondWith(cacheFirst(FONT_CACHE, request));
    return;
  }
  // Recitation audio and other sites stream directly.
  if (url.origin !== self.location.origin) return;

  // Pages: always try for the newest app, fall back to the cached one offline.
  if (request.mode === 'navigate') {
    event.respondWith((async () => {
      try {
        const fresh = await fetch(request);
        if (fresh.ok) (await caches.open(CACHE)).put('index.html', fresh.clone());
        return fresh;
      } catch (_) {
        return (await caches.match('index.html', { cacheName: CACHE })) || Response.error();
      }
    })());
    return;
  }
  if (url.pathname.endsWith('/sw.js')) return;
  event.respondWith(cacheFirst(CACHE, request));
});

async function cacheFirst(cacheName, request) {
  const cache = await caches.open(cacheName);
  const hit = await cache.match(request, { ignoreSearch: cacheName === CACHE });
  if (hit) return hit;
  const response = await fetch(request);
  if (response.ok && (response.type === 'basic' || response.type === 'cors')) {
    cache.put(request, response.clone());
  }
  return response;
}

// Prayer and reminder notifications (shown by the app while it is open).
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const route = (event.notification.data && event.notification.data.route) || '';
  event.waitUntil((async () => {
    const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of windows) {
      if ('focus' in client) {
        await client.focus();
        if (route) client.postMessage({ type: 'hidayah-notification', route });
        return;
      }
    }
    const target = route ? `./?notification_route=${encodeURIComponent(route)}` : './';
    await self.clients.openWindow(target);
  })());
});
