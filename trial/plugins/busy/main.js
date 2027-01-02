// Reads, shows, moves, takes away, fills in and clicks on each page, without a break, so that whatever happens to the page happens in the middle of that.
hemo.on('page', async p => {
    const shown = []
    p.on('appears', 'p', () => 0)
    p.on('click', 'a', () => 0)
    for (let k = 1; ; k++) {
        try {
            const all = await p.read('p, a, input, textarea, video, iframe', 'text', 'html', 'value', 'box', 'seen', 'href')
            const x = all[k * 7 % all.length]
            if (x) {
                shown.push(await p.put(`<style>b { background: #fd5 }</style><b>${k}</b><button>one</button><input>`, k % 3 ? { after: x.el } : k % 2 ? { before: x.el } : { inside: x.el }))
                shown.at(-1).on('click', 'button', () => shown.at(-1)?.show(`<b>${k}</b>`))
            }
            if (shown.length > 6) await shown.shift().remove()
            if (shown[2]) await shown[2].show(`<table><tr><td>${'x '.repeat(k % 40)}</table>`)
            const field = all.find(x => x.value != null)
            if (field && k % 5 == 0) await p.fill(field.el, 'filled ' + k)
            if (k % 11 == 0) await p.film({ rate: 1 + k % 4 / 4 })
            // Not the one that opens a tab each time: 290 pages at once would come to hundreds.
            const link = all.filter(x => x.href && !x.href.includes('gone'))[k % 13]
            if (link && k % 60 == 0) await p.click(link.el)
        } catch (e) { if (/gone/.test(e)) return }
        await new Promise(r => setTimeout(r, k % 10 * 12))
    }
})
