const LETTERS = 'sadfjklewcmpgh', MANY = LETTERS.length
const WHAT = 'a[href], button, input, select, textarea, summary, [role=button], [role=link], [role=tab], [role=menuitem], [role=checkbox], [onclick], [contenteditable=true]'
const STYLE = '<style>b { position: fixed; padding: 0 4px; border: 1px solid #0006; border-radius: 4px; font: 600 12px/16px sans-serif; color: black; background: #fd5 }</style>'

hemo.on('page', p => {
    let isOn = false
    p.on('key', 'f', async () => {
        if (isOn) return
        isOn = true
        const all = (await p.read(WHAT, 'seen', 'box')).filter(x => x.seen).slice(0, MANY ** 2)
        if (!all.length) return isOn = false
        // Two letters for each as soon as one isn't enough.
        const names = all.map((_, i) => (all.length > MANY ? LETTERS[Math.floor(i / MANY)] : '') + LETTERS[i % MANY])
        const html = typed => STYLE + all.map(({ box: [x, y] }, i) => names[i].startsWith(typed) ? `<b style="left: ${Math.max(x, 0)}px; top: ${Math.max(y, 0)}px">${names[i].slice(typed.length)}</b>` : '').join('')
        const labels = await p.put(html(''))
        let typed = ''
        const off = p.on('key', '*', key => {
            typed += key
            if (names.some(n => n !== typed && n.startsWith(typed))) return labels.show(html(typed))
            // It is one of them, or Escape or any other key takes them away.
            off()
            labels.remove()
            isOn = false
            if (names.includes(typed)) p.click(all[names.indexOf(typed)])
        }, { stops: true })
    }, { stops: true })
})
