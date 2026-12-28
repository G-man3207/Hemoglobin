(async () => {
  const o = {}; const html = document.documentElement.outerHTML; o.html = html.length; o.says = /available right now/.test(document.body.innerText)
  o.sjs = document.querySelectorAll('script[data-sjs]').length; o.scripts = document.scripts.length
  const count = {}; for (const m of html.matchAll(/"([a-z_]*action_?bar[a-z_]*)":(null|\{|\[)/gi)) { const k = m[1] + ':' + m[2]; count[k] = (count[k] || 0) + 1 } o.bars = count
  const names = {}; for (const m of html.matchAll(/"(adp_[A-Za-z0-9_]+|preloaderID)":?/g)) names[m[1]] = (names[m[1]] || 0) + 1; o.adp = names
  o.labels = [...html.matchAll(/"label":"([A-Za-z0-9_$]+)"/g)].map(m => m[1]).slice(0, 60)
  const urls = [...new Set([...performance.getEntriesByType('resource').map(r => r.name), ...[...document.scripts].map(s => s.src)].filter(n => /rsrc\.php/.test(n) && /\.js/.test(n)))]; o.js = urls.length
  o.found = []
  for (const u of urls) { try { const t = await (await fetch(u)).text(), i = t.indexOf('is null on Comet'); if (i >= 0) { const at = t.lastIndexOf('__d("', i); o.found.push(u.slice(-40) + ' @' + i + ' ' + t.slice(Math.max(at, i - 2600), i + 500)) } } catch (e) { o.failed = (o.failed || 0) + 1 } }
  return JSON.stringify(o)
})()
