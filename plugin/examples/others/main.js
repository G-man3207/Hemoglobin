// `hemo others` says whom pages asked besides their own website, the most often first: what your page needs from
// elsewhere, or who follows people and isn't in `adblock/quiet_names.blood` yet.
const asked = new Map

hemo.on('request', ({ url, page }) => {
    const { host } = new URL(url)
    if (host === new URL(page).host) return
    asked.set(host, (asked.get(host) ?? 0) + 1)
    // `return { block: true }` would keep it from going out, and `{ redirect: url }` asks for the same address without some parts of what is behind its `?`.
})

hemo.command('others', 'Whom pages asked besides their own website, most first', () =>
    [...asked].sort((a, b) => b[1] - a[1]).map(([host, count]) => `${count} ${host}`).join('\n') || 'Nobody so far')
