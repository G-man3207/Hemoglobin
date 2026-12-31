// slow_pictures.mjs [PORT] [MS]: a page whose pictures for wide views take 45 s, and those for narrow ones no time. Open it wide, and make it narrow while they are still coming: in Chrome 159 all of them are narrow at once,
// and nobody waits for the others any longer. Used in engine/page/resources.blood.
import { createServer } from 'node:http'
const svg = (width, color) => `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="60"><rect width="100%" height="100%" fill="${color}"/></svg>`
const page = `<!doctype html><meta charset=utf-8><title>Slow pictures</title><style>img { display: block; margin: 4px }</style>
<picture><source media="(max-width: 600px)" srcset="narrow.svg?a"><img src="wide.svg?a"></picture><img srcset="narrow.svg?b 400w, wide.svg?b 2400w" sizes=100vw>
<picture><source media="(max-width: 600px)" srcset="narrow.svg?c"><img loading=lazy src="wide.svg?c"></picture>`
createServer((q, r) => {
  const [is_wide, is_picture] = [q.url.includes('wide'), q.url.includes('.svg')]
  setTimeout(() => { r.writeHead(200, { 'content-type': is_picture ? 'image/svg+xml' : 'text/html', 'cache-control': 'no-store' }); r.end(is_picture ? svg(is_wide ? 300 : 100, is_wide ? 'red' : 'green') : page) }, is_wide ? +(process.argv[3] ?? 45000) : 0)
}).listen(+(process.argv[2] ?? 8137), '127.0.0.1')
