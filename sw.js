// Guarda los archivos de la app y la librería de Supabase para que abra sin conexión.
// Los datos se guardan aparte, en el propio navegador (localStorage).
const CACHE = "viaje-panama-v16";
const ARCHIVOS = ["./", "index.html", "manifest.json", "avatar.jpg", "favicon.png", "icon-180.png", "apple-touch-icon.png", "icon-192.png", "icon-512.png",
  "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"];
self.addEventListener("install", e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(ARCHIVOS))); self.skipWaiting(); });
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))));
  self.clients.claim();
});
self.addEventListener("fetch", e => {
  if (e.request.method !== "GET") return;
  const u = new URL(e.request.url);
  const propio = u.origin === location.origin, cdn = u.hostname === "cdn.jsdelivr.net";
  if (!propio && !cdn) return; // Supabase (datos): nunca en caché
  // Primero la red; sin conexión, lo guardado.
  e.respondWith(fetch(e.request).then(r => {
    if (r.ok || r.type === "opaque") { const copia = r.clone(); caches.open(CACHE).then(c => c.put(e.request, copia)); }
    return r;
  }).catch(() => caches.match(e.request, { ignoreSearch: propio })));
});
