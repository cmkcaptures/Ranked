// SITE SWITCH: true = Ranked is switched off for everyone (no app, no Supabase calls). Set to false to turn it back on.
const SITE_OFF = false

try { document.documentElement.dataset.theme = localStorage.getItem('ranked.theme') || 'ink' } catch {}
if (SITE_OFF) {
  document.title = 'Ranked · offline'
  document.getElementById('root').innerHTML = '<div style="min-height:100vh;display:grid;place-items:center;background:#151418;color:#e9e2d0;font-family:Inter,sans-serif;text-align:center;padding:16px"><div><h1 style="font:400 56px Bangers,Impact,sans-serif;color:#ffd84a;margin:0">RANKED IS OFFLINE</h1><p style="opacity:.75">Taking a break. Back soon.</p></div></div>'
  // drop the old offline cache so nobody keeps loading the old app
  navigator.serviceWorker?.getRegistrations?.().then(rs => rs.forEach(r => r.unregister())).catch(() => {})
} else {
  Promise.all([import('react'), import('react-dom/client'), import('./App.jsx'), import('./anilistAuth.js'),
    import('./styles.css'), import('./theme.css'), import('./manga.css'), import('./sfx.js'), import('./track.js')])
    .then(([React, { createRoot }, { default: App }, { captureToken }]) => {
      captureToken() // AniList login redirect lands back here with #access_token
      createRoot(document.getElementById('root')).render(React.createElement(App))
      // installable app: offline shell (production only, so dev hot-reload isn't cached)
      if ('serviceWorker' in navigator && import.meta.env.PROD) navigator.serviceWorker.register(`${import.meta.env.BASE_URL}sw.js`).catch(() => {})
    })
}
