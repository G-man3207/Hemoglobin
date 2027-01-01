hemo.on('panel', async p => {
    const note = await p.put('<label>Note <input></label> <button>Copy</button>')
    if (hemo.kept) await note.fill('input', hemo.kept)
    note.on('input', 'input', ({ value }) => hemo.keep(value))
    note.on('click', 'button', async () => {
        if (hemo.kept) await hemo.copy(hemo.kept)
        p.close()
    })
})
