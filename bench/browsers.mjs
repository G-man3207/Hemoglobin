// The same work for several browsers, over Puppeteer: how long they take to start, to read one page and to read a whole website, with how
// much memory, and how quick their scripts are. Linux only. For Hemoglobin and Chrome, with the documentation of Python as the website:
//
//     npm install puppeteer-core
//     curl -O https://docs.python.org/3/archives/python-3.15-docs-html.zip && unzip python-3.15-docs-html.zip
//     sudo node browsers.mjs python-3.15-docs-html hemo=../hemo chrome=/usr/bin/google-chrome
//
// Only root sees how much memory the pages of Hemoglobin have.
import { createServer } from 'node:http'
import { readdirSync, readFileSync, realpathSync, statSync } from 'node:fs'
import { cpus } from 'node:os'
import { dirname, extname, join, relative } from 'node:path'
import puppeteer from 'puppeteer-core'

const [folder, ...browsers] = process.argv.slice(2)
const TABS = 4, STARTS = 20
const TYPES = { '.html': 'text/html', '.css': 'text/css', '.js': 'text/javascript', '.svg': 'image/svg+xml', '.png': 'image/png' }

const files = new Map(readdirSync(folder, { recursive: true, withFileTypes: true }).filter(f => f.isFile())
    .map(f => join(f.parentPath, f.name)).map(path => ['/' + relative(folder, path), readFileSync(path)]))
const server = createServer((ask, answer) => {
    const path = decodeURI(new URL(ask.url, 'http://localhost').pathname), body = files.get(path)
    answer.writeHead(body ? 200 : 404, { 'Content-Type': TYPES[extname(path)] ?? 'application/octet-stream' }).end(body)
})
await new Promise(done => server.listen(0, '127.0.0.1', done))
const pages = [...files.keys()].filter(path => path.endsWith('.html')).sort().map(path => `http://127.0.0.1:${server.address().port}${path}`)

const start = program => puppeteer.launch(program.includes('hemo') ? { browser: 'firefox', executablePath: program } : { executablePath: program, args: ['--no-sandbox'] })

async function read(tab, address) {
    await tab.goto(address)
    return tab.evaluate(() => [document.title, document.links.length, document.body.innerText.length])
}

/** The memory of a process and of all that it started, in MiB. What several share counts once. */
function memory(of) {
    const children = new Map
    for (const pid of readdirSync('/proc').filter(name => /^\d+$/.test(name))) {
        try {
            const parent = readFileSync(`/proc/${pid}/stat`, 'utf8').replace(/.*\) . /s, '').split(' ')[0]
            children.set(parent, [...children.get(parent) ?? [], pid])
        } catch {}
    }
    let sum = 0
    for (const pids = [String(of)]; pids.length;) {
        const pid = pids.pop()
        pids.push(...children.get(pid) ?? [])
        try {
            sum += +readFileSync(`/proc/${pid}/smaps_rollup`, 'utf8').match(/^Pss: +(\d+)/m)[1]
        } catch (error) {
            if (error.code == 'EACCES') throw error
        }
    }
    return sum / 1024
}

/** How much disk a program takes: Hemoglobin is one file, and others are a folder. */
function size(program) {
    const path = realpathSync(program)
    if (program.includes('hemo')) return statSync(path).size / 1e6
    return readdirSync(dirname(path), { recursive: true, withFileTypes: true }).filter(f => f.isFile()).reduce((sum, f) => sum + statSync(join(f.parentPath, f.name)).size, 0) / 1e6
}

/** The score of Speedometer 3.1, where scripts change pages all the time. More is better. */
async function speed(program) {
    const browser = await start(program), tab = (await browser.pages())[0] ?? await browser.newPage()
    await tab.goto('https://browserbench.org/Speedometer3.1/?startAutomatically&iterationCount=5')
    await tab.waitForFunction('benchmarkClient._hasResults', { timeout: 1200000, polling: 1000 })
    const score = await tab.evaluate('benchmarkClient.metrics.Score.mean')
    await browser.close()
    return score
}

const rest = ms => new Promise(done => setTimeout(done, ms))
const median = numbers => numbers.sort((a, b) => a - b)[numbers.length >> 1]
const names = [], rows = [], texts = []
for (const [name, program] of browsers.map(b => b.split('='))) {
    const starts = []
    for (let i = 0; i < STARTS; i++) {
        const from = performance.now()
        const browser = await start(program)
        await read((await browser.pages())[0] ?? await browser.newPage(), pages[0])
        await browser.close()
        starts.push(performance.now() - from)
    }
    const browser = await start(program), left = [...pages], pid = browser.process().pid
    await read(await browser.newPage(), pages[0])
    await rest(2000)
    const alone = memory(pid), all = {}
    let most = 0, running = true
    const watch = (async () => { while (running) { most = Math.max(most, memory(pid)); await rest(200) } })()
    const from = performance.now()
    await Promise.all(Array.from({ length: TABS }, async () => {
        const tab = await browser.newPage()
        for (let page; page = left.shift();) all[page] = await read(tab, page)
    }))
    const took = performance.now() - from
    running = false
    await watch
    names.push(`${name} (${await browser.version()})`)
    await browser.close()
    texts.push(all)
    rows.push([`${size(program).toFixed(0)} MB`, `${median(starts).toFixed(0)} ms`, `${alone.toFixed(0)} MiB`, `${(took / 1000).toFixed(1)} s`, `${most.toFixed(0)} MiB`, (await speed(program)).toFixed(1)])
}
server.close()
console.log(`${cpus()[0].model}, ${cpus().length} cores\n\n| | ${names.join(' | ')} |\n|---|${names.map(() => '---:|').join('')}`)
const what = ['The program on the disk', 'Start, read a page, end', 'Memory with one page open', `Read ${pages.length} pages in ${TABS} tabs`, 'Most memory for that', 'Speedometer 3.1, more is better']
what.forEach((text, i) => console.log(`| ${text} | ${rows.map(row => row[i]).join(' | ')} |`))
// Whoever leaves something out is quick.
const odd = pages.filter(page => texts.some(all => JSON.stringify(all[page]) != JSON.stringify(texts[0][page])))
console.log(odd.length ? `\nThey read something else on ${odd.length} pages: ${odd.slice(0, 9).map(page => new URL(page).pathname).join(' ')}` : '\nTitles, numbers of links and lengths of the texts are the same on all pages.')
