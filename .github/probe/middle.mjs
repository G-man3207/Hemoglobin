// middle.mjs PROGRAM|firefox|chrome: what is selected after a click with the middle or right button on other things, and what a double click and Control with keys do in a password
import { createRequire } from 'node:module'
const puppeteer = createRequire(process.env.LIB ?? '/root/js-tool/libs/codeceptjs/package.json')('puppeteer'), who = process.argv[2], chrome = /chrome/.test(who)
const b = await puppeteer.launch({ browser: chrome ? 'chrome' : 'firefox', executablePath: who, headless: true, args: chrome ? ['--no-sandbox'] : [] }), p = await b.newPage()
const box = (i, h) => `<div style="position:absolute;left:0;top:${i * 40}px;width:300px;height:30px">${h}</div>`, things = ['<p id=sel style="margin:0">selected words</p>', '<p id=text style="margin:0">other text here</p>', '<a id=link href="#x">a link here</a>', '<button id=button>button</button>', '<div id=empty style="height:30px"></div>', '<input id=field value=field>', '<div id=edit contenteditable>an editor</div>', '<div id=none style="user-select:none">not to select</div>', '<div id=stop onmousedown="event.preventDefault()">prevented</div>', '<img id=img width=50 height=20>', '<span id=pstop onpointerdown="event.preventDefault()">pointer prevented</span>']
await p.goto('data:text/html,<!doctype html><body style="margin:0;font:16px monospace">' + encodeURIComponent(things.map((h, i) => box(i, h)).join('') + '<input id=pw type=password style="position:absolute;left:0;top:500px;width:200px"><input id=tx style="position:absolute;left:0;top:540px;width:200px">'))
for (const button of ['left', 'middle', 'right']) for (let i = 0; i < things.length; i++) {
  await p.evaluate(() => { document.activeElement.blur(); getSelection().selectAllChildren(document.querySelector('#sel')) })
  await p.mouse.move(30, i * 40 + 10); await p.mouse.down({ button }); const down = await p.evaluate(() => getSelection().type + ' ' + getSelection()); await p.mouse.up({ button }); await p.keyboard.press('Escape'); await new Promise(f => setTimeout(f, 60))
  console.log(button, things[i].match(/id=(\w+)/)[1], '|', down, '|', await p.evaluate(() => getSelection().type + ' ' + getSelection() + ' ' + (document.activeElement.id || document.activeElement.nodeName)))
}
const where = id => p.evaluate(id => { const e = document.querySelector('#' + id); return e.selectionStart + '-' + e.selectionEnd + ' ' + e.value.length }, id), control = async k => { await p.keyboard.down('Control'); await p.keyboard.press(k); await p.keyboard.up('Control') }
for (const id of ['pw', 'tx']) for (const v of ['one two-three four', '1.é']) {
  const set = () => p.evaluate((id, v) => { const e = document.querySelector('#' + id); e.blur(); e.value = v; e.focus(); e.setSelectionRange(v.length, v.length) }, id, v)
  await set(); await p.mouse.click(20, id === 'pw' ? 510 : 550, { count: 2 }); console.log(id, v, 'double |', await where(id))
  await set(); await control('ArrowLeft'); console.log(id, v, 'Control+Left |', await where(id)); await control('ArrowRight'); console.log(id, v, 'and Right |', await where(id))
  await set(); await control('Backspace'); console.log(id, v, 'Control+Backspace |', await where(id)); await set(); await p.keyboard.press('Home'); await control('Delete'); console.log(id, v, 'Control+Delete |', await where(id))
}
await Promise.race([b.close(), new Promise(f => setTimeout(f, 3000))]); process.exit()
