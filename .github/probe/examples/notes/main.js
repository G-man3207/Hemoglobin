// What somebody types searches their notes, Enter keeps it as a new one, and a click copies one.
const STYLE = `<style>
    ul { margin: 8px 0 0; padding: 0; list-style: none }
    li { display: flex }
    button { padding: 6px 8px; border: 0; border-radius: 8px; font: inherit; color: inherit; background: none }
    button:hover { background: #8883 }
    .note { flex: 1; min-width: 0; overflow-wrap: anywhere; text-align: start }
    small { display: block; opacity: 0.7 }
</style>`
const plain = text => text.replace(/[&<"]/g, c => `&#${c.charCodeAt(0)};`)
const notes = () => hemo.kept ?? []

hemo.on('panel', async p => {
    const site = p.url && new URL(p.url).host
    const list = typed => {
        const found = notes().filter(n => n.text.toLowerCase().includes(typed.trim().toLowerCase()))
        if (!found.length) return `<p>${typed ? 'Enter keeps this as a note' : 'No notes yet'}</p>`
        // Those from the website in front come first.
        found.sort((a, b) => (b.site === site) - (a.site === site))
        return `${STYLE}<ul>${found.map(({ id, text, site }) => `<li><button class=note value=${id}>${plain(text)}<small>${plain(site)}</small></button><button class=remove value=${id} aria-label="Remove “${plain(text)}”">×</button>`).join('')}</ul>`
    }
    const field = await p.put(`<style>
        input { box-sizing: border-box; width: 100%; padding: 6px 8px; font: inherit }
        input::placeholder { color: color-mix(in srgb, FieldText 65%, Field) }
    </style><input placeholder="Search, or write a note" aria-label="Search, or write a note">`)
    // It lies apart from the field, so that a new list leaves alone what somebody types.
    const shown = await p.put(list(''))
    const typed = async () => (await field.read('input', 'value'))[0].value
    const idOf = async what => +(await p.read(what, 'value'))[0].value

    p.on('input', 'input', ({ value }) => shown.show(list(value)))
    p.on('key', 'Enter', async () => {
        // On a button it is a click.
        const text = (await field.read('input:focus', 'value'))[0]?.value.trim()
        if (!text) return
        await hemo.keep([{ id: Date.now(), text, site }, ...notes()])
        await field.fill('input', '')
        shown.show(list(''))
    })
    p.on('click', '.note', async what => {
        const id = await idOf(what)
        await hemo.copy(notes().find(n => n.id === id).text)
        p.close()
    })
    p.on('click', '.remove', async what => {
        const id = await idOf(what)
        await hemo.keep(notes().filter(n => n.id !== id))
        shown.show(list(await typed()))
    })
})
