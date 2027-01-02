import { spawn } from 'node:child_process'
const wait = ms => new Promise(r => setTimeout(r, ms)), port = 9333
const p = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', ['--headless=new', `--remote-debugging-port=${port}`, '--user-data-dir=/tmp/c-fallback', '--no-first-run', 'about:blank'], { stdio: 'ignore' })
let page
for (let i = 0; i < 150 && !page; i++) { await wait(200); try { page = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t => t.type === 'page') } catch {} }
const ws = new WebSocket(page.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r)
let n = 0; const waits = new Map(); ws.onmessage = m => { const x = JSON.parse(m.data); waits.get(x.id)?.(x.result ?? x.error) }
const ask = (method, params = {}) => new Promise(r => { waits.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })) })
const said = { korean: ['한국어 웹'], japanese: ['日本語のカタカナ', 'ja'], 'japanese without lang': ['日本語のカタカナ'], han: ['中文网页浏览器'], 'han zh-CN': ['中文网页浏览器', 'zh-CN'], 'han zh-TW': ['中文網頁瀏覽器', 'zh-TW'], 'han ja': ['中文漢字', 'ja'], 'han ko': ['中文漢字', 'ko'],
  hebrew: ['דפדפן'], arabic: ['متصفح ويب'], persian: ['مرورگر وب', 'fa'], urdu: ['براؤزر', 'ur'], thai: ['เว็บเบราว์'], hindi: ['वेब ब्राउज़र'], bengali: ['ওয়েব ব্রাউজার'], tamil: ['வலை உலாவி'], telugu: ['వెబ్ బ్రౌజర్'], kannada: ['ವೆಬ್ ಬ್ರೌಸರ್'], malayalam: ['വെബ് ബ്രൗസർ'],
  gujarati: ['વેબ બ્રાઉઝર'], gurmukhi: ['ਵੈੱਬ ਬਰਾਊਜ਼ਰ'], oriya: ['ୱେବ'], sinhala: ['වෙබ්'], khmer: ['កម្មវិធី'], lao: ['ເວັບ'], myanmar: ['ဝဘ်'], tibetan: ['དྲ་བ'], georgian: ['ბრაუზერი'], armenian: ['զննարկիչ'], amharic: ['አሳሽ'], cherokee: ['ᏣᎳᎩ'], mongolian: ['ᠮᠣᠩᠭᠣᠯ'],
  greek: ['Περιηγητής'], russian: ['Веб-браузер'], polish: ['źdźbło'], viet: ['Trình duyệt'], ipa: ['ˈhiːməˌɡloʊbɪn'] }
const signs = '✓✗✔✕✖★☆•·●○◦◆◇■□▪▲▼►◄▶◀▸▾▴◂☐☑☒→←↑↓↔⇒⇐⟶➜➤➔↗↩↻⟳∞≠≈≤≥∑∫√∂∆πµ⌘⌥⇧⌃⏎⌫⎋⇥⌦␣♠♥♦♣♪♫☎✉☰⋮⋯…‹›«»№™®©℃½⅓¼¹²³①②❶Ⅳ〒₿₽₺₴₩₦₫฿¢₹❤☀☁☂☃☕⚡⚠⚙✂✈✏✨❄❗❓⭐⏰⏳⏸⏹♻♿⚽✌☝𝐀𝒜ℝℕ┌─│█▒░◉❯❮'
const families = ['system-ui', 'Helvetica', '"Helvetica Neue"', 'Arial', 'Georgia', 'Times', 'Menlo', 'Verdana']
const html = '<!doctype html><meta charset=utf-8>' + families.map((f, i) => Object.entries(said).map(([k, [t, l]], j) => `<p id=t${i}_${j} style='font:16px ${f}'${l ? ` lang=${l}` : ''}>${t}</p>`).join('') + (i < 4 ? [...signs].map((c, j) => `<p id=s${i}_${j} style='font:16px ${f}'>${c}</p>`).join('') : '')).join('')
await ask('Page.enable'); await ask('DOM.enable'); await ask('CSS.enable')
const { frameTree } = await ask('Page.getFrameTree'); await ask('Page.setDocumentContent', { frameId: frameTree.frame.id, html }); await wait(2500)
const { root } = await ask('DOM.getDocument', { depth: 1 })
const used = async id => { const { nodeId } = await ask('DOM.querySelector', { nodeId: root.nodeId, selector: '#' + id }); return ((await ask('CSS.getPlatformFontsForNode', { nodeId })).fonts ?? []).map(x => `${x.familyName} (${x.postScriptName}) x${x.glyphCount}`).join(' + ') }
for (const [i, f] of families.entries()) for (const [j, k] of Object.keys(said).entries()) console.log(`${f} | ${k} | ${await used(`t${i}_${j}`)}`)
for (const [i, f] of families.slice(0, 4).entries()) { const by = new Map(); for (const [j, c] of [...signs].entries()) { const k = (await used(`s${i}_${j}`)).replace(/ x\d+/, ''); by.set(k, (by.get(k) ?? '') + c) }; for (const [k, v] of by) console.log(`${f} | signs ${v} | ${k}`) }
const own = { ja: '日本語かな', ko: '한국어', 'zh-CN': '中文网页', 'zh-TW': '中文網頁', 'zh-HK': '中文網頁', hi: 'वेब', ur: 'براؤزر', ar: 'متصفح', he: 'דפדפן', th: 'เว็บ', ru: 'Веб', en: 'Web' }
const names = ['', 'serif', 'sans-serif', 'monospace', 'cursive', 'fantasy', 'system-ui', 'ui-serif', 'ui-rounded', 'ui-monospace', 'math', '"No Such Font"']
await ask('Page.setDocumentContent', { frameId: frameTree.frame.id, html: '<!doctype html><meta charset=utf-8>' + Object.entries(own).map(([l, t], i) => names.map((f, j) => `<p id=g${i}_${j} lang=${l} style='font-size:16px${f ? ';font-family:' + f : ''}'>${t}</p><p id=l${i}_${j} lang=${l} style='font-size:16px${f ? ';font-family:' + f : ''}'>Web</p><p id=b${i}_${j} lang=${l} style='font-weight:700;font-size:16px${f ? ';font-family:' + f : ''}'>${t}</p>`).join('')).join('') }); await wait(2500)
root.nodeId = (await ask('DOM.getDocument', { depth: 1 })).root.nodeId
for (const [i, l] of Object.keys(own).entries()) for (const [j, f] of names.entries()) console.log(`${l} | ${f || 'no family'} | ${await used(`g${i}_${j}`)} | Latin ${await used(`l${i}_${j}`)} | bold ${await used(`b${i}_${j}`)}`)
p.kill(); process.exit(0)
