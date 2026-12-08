{{flutter_js}}
{{flutter_build_config}}

async function prepareOfflineReader() {
  const build = _flutter.buildConfig;
  // Flutter produces the precache manifest alongside content-hashed entrypoints.
  if (!navigator.serviceWorker || !build.useLocalCanvasKit ||
      !build.builds.some(entry => /^main\.dart\.[\da-f]+\.js$/.test(entry.mainJsPath || ''))) return;

  const manifestUrl = new URL('precache_manifest.json', document.baseURI);
  const response = await fetch(manifestUrl, {cache: 'no-store'});
  if (!response.ok) throw new Error(`Offline manifest returned ${response.status}`);
  const digest = await crypto.subtle.digest('SHA-256', await response.arrayBuffer());
  const version = Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2, '0')).join('');
  const url = new URL('offline-worker.js', document.baseURI);
  url.searchParams.set('version', version);
  const registration = await navigator.serviceWorker.register(url, {updateViaCache: 'none'});
  if (registration.active) return;
  const installing = registration.installing;
  if (!installing) return;
  await new Promise((resolve, reject) => {
    function check() {
      if (installing.state === 'activated') resolve();
      if (installing.state === 'redundant') reject(new Error('Offline shell installation failed'));
    }
    installing.addEventListener('statechange', check);
    check();
  });
}

prepareOfflineReader()
  .catch(error => console.debug('Offline reader shell update unavailable', error))
  .finally(() => _flutter.loader.load());
