hemo.on('page', p => {
    p.on('key', ']', async () => {
        const film = await p.film()
        if (film) p.film({ rate: film.rate + 0.25 })
    })
})
