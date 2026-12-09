const CACHE='coop-ledger-v7';
const APP_FILES=['./','./index.html','./auth.html','./styles.css','./app.js','./manifest.json','./supabase/config.js','./supabase/client.js','./supabase/data-sync.js','./supabase/auth.js'];
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(APP_FILES)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('coop-ledger-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
  const url=new URL(e.request.url);
  if(url.hostname==='cdn.jsdelivr.net'&&url.pathname.includes('@supabase/supabase-js')){
    e.respondWith(caches.match(e.request).then(async cached=>{if(cached)return cached;const response=await fetch(e.request);if(response.ok||response.type==='opaque'){const copy=response.clone();caches.open(CACHE).then(c=>c.put(e.request,copy)).catch(()=>{})}return response}).catch(()=>caches.match(e.request)));
    return;
  }
  if(url.origin===self.location.origin&&url.pathname.endsWith('/supabase/config.js')){
    e.respondWith(fetch(e.request).then(response=>{
      if(response.ok)caches.open(CACHE).then(c=>c.put(e.request,response.clone())).catch(()=>{});
      return response;
    }).catch(()=>caches.match(e.request)));
    return;
  }
  if(url.origin===self.location.origin&&/\.(?:html|js)$/i.test(url.pathname)){
    e.respondWith(fetch(e.request).then(response=>{
      if(response.ok)caches.open(CACHE).then(c=>c.put(e.request,response.clone())).catch(()=>{});
      return response;
    }).catch(()=>caches.match(e.request)));
    return;
  }
  if(url.origin===self.location.origin)e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request).catch(()=>caches.match('./index.html'))));
});
