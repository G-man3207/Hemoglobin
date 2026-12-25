// Keeps out companies that show ads or follow people from site to site. Their own sites still work.
// `hemo blocked` says how much, and from whom. More names go into the list, one in each line.
const names = new Set(`
2mdn.net
adform.net
adnxs.com
adsafeprotected.com
adsrvr.org
amazon-adsystem.com
bat.bing.com
bidswitch.net
casalemedia.com
chartbeat.com
chartbeat.net
clarity.ms
criteo.com
criteo.net
demdex.net
doubleclick.net
doubleverify.com
facebook.net
fullstory.com
google-analytics.com
googleadservices.com
googlesyndication.com
googletagmanager.com
googletagservices.com
hotjar.com
id5-sync.com
liadm.com
media.net
moatads.com
mookie1.com
mouseflow.com
openx.net
outbrain.com
permutive.com
pubmatic.com
quantserve.com
rlcdn.com
rubiconproject.com
scorecardresearch.com
sharethrough.com
smartadserver.com
taboola.com
teads.tv
`.trim().split('\n'))

const blocked = new Map()

// The name in the list that a host is or belongs to.
function listed(host) {
    for (const parts = host.split('.'); parts.length > 1; parts.shift()) if (names.has(parts.join('.'))) return parts.join('.')
}

hemo.on('request', ({ url, page }) => {
    const name = listed(new URL(url).hostname)
    if (!name || name === listed(new URL(page).hostname)) return
    blocked.set(name, (blocked.get(name) ?? 0) + 1)
    return { block: true }
})

hemo.command('blocked', 'What the blocker kept out, most first', () =>
    [...blocked].sort((a, b) => b[1] - a[1]).map(([name, count]) => `${count} ${name}`).join('\n') || 'Nothing so far')
