// Jumps over the paid parts of films on YouTube that people have marked at SponsorBlock (https://sponsor.ajay.app, CC BY-NC-SA 4.0).
// Their server hears four letters of a hash of the film's number, which thousands of films have in common, and never which one it is.
{
    let film, parts = []

    const ask = async id => {
        film = id
        parts = []
        if (!id) return
        const hash = new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(id)))
        const start = [...hash.slice(0, 2)].map(x => x.toString(16).padStart(2, '0')).join('')
        const all = await (await fetch(`https://sponsor.ajay.app/api/skipSegments/${start}?category=sponsor`)).json()
        if (film === id) parts = all.find(x => x.videoID === id)?.segments.map(x => x.segment) ?? []
    }

    addEventListener('timeupdate', ({ target }) => {
        const id = new URL(location).searchParams.get('v') ?? location.pathname.match(/^\/(?:embed|shorts)\/([^/]+)/)?.[1]
        if (id !== film) ask(id).catch(() => 0)
        // Whoever jumps into the middle of one wants to see it. And an ad plays in the same place as the film.
        const part = parts.find(([from]) => target.currentTime >= from && target.currentTime < from + 1)
        if (part && !document.querySelector('.ad-showing')) target.currentTime = part[1]
    }, true)
}
