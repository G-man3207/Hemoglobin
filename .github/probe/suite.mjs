// "Start, read a page, end" through Puppeteer, in turns: node suite.mjs ROUNDS name=program ... Says the median of the whole and of its three parts, and how many files the folder of the suite holds.
import { createServer } from 'node:http'
import puppeteer from 'puppeteer-core'
const [rounds, ...programs] = process.argv.slice(2), page = `<!doctype html><title>page</title><h1>A page</h1>${'<p>The train leaves on time, and the soup is warm. <a href=/>on</a>'.repeat(200)}`
const server = createServer((ask, answer) => { answer.writeHead(200, { 'Content-Type': 'text/html', 'Set-Cookie': 'a=b; Max-Age=9999' }).end(page) }); await new Promise(done => server.listen(0, '127.0.0.1', done)); const at = `http://127.0.0.1:${server.address().port}/`
const all = new Map(programs.map(x => [x.split('=')[0], []])), median = a => a.toSorted((x, y) => x - y)[a.length >> 1]
for (let i = -2; i < +rounds; i++) for (const x of programs) {
    const [name, ...rest] = x.split('='), executablePath = rest.join('='), ours = executablePath.includes('hemo')
    try {
        const a = performance.now(), b = await puppeteer.launch(ours ? { browser: 'firefox', executablePath } : { executablePath }), t = performance.now(), tab = (await b.pages())[0] ?? await b.newPage()
        await tab.goto(at); await tab.evaluate(() => { localStorage.a = document.links.length; return document.title }); const c = performance.now(); await b.close(); const d = performance.now()
        if (i >= 0) all.get(name).push([d - a, t - a, c - t, d - c])
    } catch (e) { console.log(`  ${name}, round ${i}: ${e.message.split('\n')[0]}`) }
}
for (const [name, a] of all) if (a.length) console.log(`  ${name}: ${['all', 'start', 'page', 'end'].map((w, k) => `${w} ${median(a.map(x => x[k])).toFixed(1)}`).join(', ')} ms; the end from ${Math.min(...a.map(x => x[3])).toFixed(1)} to ${Math.max(...a.map(x => x[3])).toFixed(1)}; ${a.length} times`)
server.close(); process.exit(0)
