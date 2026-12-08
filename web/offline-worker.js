const scope = self.registration.scope;
const prefix = `biblenprayer-shell:${scope}:`;
const version = new URL(self.location.href).searchParams.get('version');
const cacheName = prefix + version;
const index = new URL('index.html', scope).href;

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const response = await fetch(new URL('precache_manifest.json', scope), {cache: 'no-store'});
    if (!response.ok) throw new Error('Missing Flutter asset manifest');
    const bytes = await response.arrayBuffer();
    const digest = await crypto.subtle.digest('SHA-256', bytes);
    const actual = Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2, '0')).join('');
    if (actual !== version) throw new Error('The web build changed during installation');
    const {entries} = JSON.parse(new TextDecoder().decode(bytes));
    const assets = entries.map(entry => new Request(new URL(entry.url, scope), {cache: 'reload'}));
    const cache = await caches.open(cacheName);
    await cache.addAll(assets);
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(prefix) && name !== cacheName) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(scope) || request.headers.has('Authorization')) return;
  // Flutter uses hash routes. Only the app root maps to index.html.
  const key = request.mode === 'navigate' && new URL(request.url).pathname === new URL(scope).pathname
      ? index : request;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    return await cache.match(key) || fetch(request);
  })());
});
