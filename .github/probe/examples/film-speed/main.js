hemo.on('page', p => {
    let label, timer
    const set = choose => async () => {
        const film = await p.film()
        if (!film) return
        const rate = Math.min(Math.max(choose(film.rate), 0.25), 4), [x, y] = film.box
        await p.film({ el: film.el, rate })
        // Says for a second how fast it is now.
        const html = `<style>b { position: fixed; left: ${Math.max(x, 0) + 12}px; top: ${Math.max(y, 0) + 12}px; padding: 4px 10px; border-radius: 6px; font: 600 16px sans-serif; color: white; background: #000b }</style><b>${rate}×</b>`
        if (label) await label.show(html)
        else label = await p.put(html)
        clearTimeout(timer)
        timer = setTimeout(() => label.remove(), 1000)
    }
    p.on('key', ']', set(rate => rate + 0.25))
    p.on('key', '[', set(rate => rate - 0.25))
    p.on('key', '\\', set(() => 1))
})
