# Write a plugin in ten minutes

A plugin is a folder with up to three files. Nothing is built or packed, and nobody has to approve it.

| File | |
|---|---|
| `plugin.json` | What it is called and what it may do. Always there |
| `page.css` | How pages look |
| `main.js` | What it does |

The next three are plugins of their own, each in a new folder.

## Minute 1: a style

Make a folder `wide-wikipedia`, and in it `plugin.json`:

    {
        "api": 1,
        "name": "Wide Wikipedia",
        "about": "The text of Wikipedia as wide as the window",
        "pages": ["*.wikipedia.org"]
    }

and `page.css`. What the page says itself is stronger, so add `!important`:

    .mw-page-container { max-width: none !important }
    .mw-body { grid-template-columns: minmax(0, 1fr) min-content !important }

Close Hemoglobin and start it with the plugin, from the folder that contains `wide-wikipedia`:

    hemo --plugin ./wide-wikipedia https://en.wikipedia.org/wiki/Blood

The larger the window, the more you see of it. It is there until you close that window. After a change, start it again. To keep your own window open meanwhile, start a browser of its own for it:

    hemo --session try --plugin ./wide-wikipedia https://en.wikipedia.org/wiki/Blood

## Minute 3: a key

Make a folder `faster`, and in it `plugin.json`:

    {
        "api": 1,
        "name": "Faster",
        "about": "Press ] for a faster film",
        "pages": ["*"]
    }

and `main.js`. It runs on its own, apart from all pages, hears of each page that `pages` allows, and asks for what it wants to know or to do there:

    hemo.on('page', p => {
        p.on('key', ']', async () => {
            const film = await p.film()
            if (film) p.film({ rate: film.rate + 0.25 })
        })
    })

Start `hemo --plugin ./faster`, open a page with a film, start it and press `]`.

`"*"` means all websites. Name only those that you need: whoever adds your plugin reads that list.

## Minute 6: a command

Make a folder `shout`, and in it `plugin.json`:

    {
        "api": 1,
        "name": "Shout",
        "about": "Says it louder",
        "commands": { "shout": "The words that you selected, louder" }
    }

and `main.js`:

    hemo.command('shout', 'The words that you selected, louder', ({ selection, args }) => (selection || args.join(' ')).toUpperCase())

Start `hemo --plugin ./shout https://example.com`, select some words there, and choose "The words that you selected, louder" in the menu of the right mouse button. Or type `louder` in the address bar and choose it below. A command gets the selected words without any `pages`. What it answers is shown to the user, who can copy it. It has two minutes for that, and 30 seconds when an agent calls it.

It is a command at a terminal as well. Nothing is selected there, and the words behind it come as `args`: `hemo --plugin ./shout shout hello` answers "HELLO". With `hemo --plugin ./shout mcp` an agent finds it among its `commands`, and calls `["shout", "hello"]`.

## Minute 9: give it to others

Put the folder on GitHub, or on any `https:` server. One link in your README is all that people need. On GitHub it leads to the file itself, behind "Raw":

    [Add to Hemoglobin](https://raw.githubusercontent.com/you/shout/HEAD/plugin.json)
    [Add to Hemoglobin](https://raw.githubusercontent.com/you/plugins/HEAD/shout/plugin.json)
    [Add to Hemoglobin](https://example.com/shout/plugin.json)

The first is for a repository that is the plugin, the second for one with a folder for each. Below the address bar it then says "This is a plugin for Hemoglobin." "What it may do" shows that and its files, and "Add" adds it.

Whoever only knows its name writes `you/shout`, or that address, in Settings, "Plugins", and presses "Look at it". At a terminal it is one line, and the question comes in the window that is open:

    hemo plugin add you/shout

To see the question before anybody else does, run `python3 -m http.server --bind 127.0.0.1` in the folder `shout` and open `http://localhost:8000/plugin.json`. On macOS 26 the system first asks whether Python may find devices on local networks: the page comes once you have answered, and either answer will do.

Whoever adds it gets a copy of the files as they are at that moment. Change them, and nothing changes for anybody at first: once a day the browser looks for newer files, and offers "Update…" in Settings, "Plugins", behind "Change", which shows what is new. Whoever doesn't want to wait opens the address of `plugin.json` again. "Turn off" and "Remove" are behind "Change", too.

Give your repository the topic `hemoglobin-plugin`, so that others find it.

## What it may do

It may do what stands in `plugin.json`, and nothing else. Each key is a sentence in the question that people read before they say yes, such as "Read and change pages on example.com and do anything you can do there".

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/add-dark.webp">
    <img src="assets/add-light.webp" alt="Before adding Link keys, Hemoglobin asks whether to let it read and change pages on all websites. You can read its files first.">
</picture>

| Key | |
|---|---|
| `pages` | Hosts whose pages it may read and change: `example.com`, `*.example.com`, or `*` for all. One with a port needs that: `localhost:8000` |
| `commands` | Commands by their names, each with a line that says what it does |
| `talks_to` | Hosts that its `fetch` and `hemo.open` reach. Without this they reach nobody |
| `requests` | Hosts whose requests it hears of, and may stop. Never together with `pages` or `talks_to` |

## All that `hemo` has

    hemo.on('page', p => ..)                    each page of `pages`, also those that are open already
    hemo.command(name, help, f)                 f({ selection, args }) gives the answer: text, or whatever JSON can hold
    hemo.on('request', f)                       f({ url, method, kind, page }); { block: true } stops it, { redirect: url } asks for the same address without some parts of its query
    hemo.kept, hemo.keep(value)                 one value that stays, up to 1 MB. With `--plugin` it goes with the browser
    fetch(url, { method, headers, body })       only to `talks_to`: GET or POST, with a `content-type` and no other header, and without cookies

While somebody waits for a command of yours, and for a moment after a click or a key that your `p.on` heard, it can also use these:

    hemo.open(url)                              a tab, also only at `talks_to`
    hemo.copy(text)
    hemo.save(name, text)                       a file in Downloads

And a page:

    p.url, p.inFrame
    p.read(selector, ...what)                   [{ el, .. }] with `text`, `html`, `value`, `box`, `seen` or any attribute
    p.put(html, { after: el })                  shows something of yours there, or `before` or `inside` an element, or over the page
    p.on('click', selector, f)                  what people do. Also 'key' with the name of a key, and 'appears' with a selector
    p.on(what, name, f, { stops: true })        the same, and the page doesn't hear of it. Each `on` gives a function that ends it
    p.click(el), p.fill(el, text)               as a person does it
    p.film(), p.film({ rate, time, paused })    the film or song that somebody means

`p.put` gives `{ show(html), remove(), on, read }`. Its HTML can have `<style>`, buttons, fields, tables and simple drawings. It loads nothing, and has no scripts, links or frames: hear of a click with `on`, and use `hemo.open`. Don't put it inside a text that people edit: the website would save it with the text.

## What it can't do

- **Read a password**, a code or the number of a card. Such fields have the value `null`.
- **Hold a part of the page.** An `el` is only a name for it, good for `click`, `fill` and `put`. So nothing of the page can reach your code, nor yours the page.
- **Load anything**: no picture, no font, no script from elsewhere. An address can carry away what the plugin has read.
- **Take a click by surprise.** One on what `p.put` shows counts once that has been in sight at the same place for half a second.

## While you write

- `hemo --plugin DIR` starts Hemoglobin with it, and [`plugin/examples`](../plugin/examples) has five to learn from, and to copy.
- What goes wrong in `main.js` stands in Settings, below the plugin's name, but not "The page is gone": that comes when somebody leaves a page while you ask something of it.
- **A folder without `"api": 1` is one of your own** and may do everything that you may, with `hemo.run` for every command of the browser. It can't be added from an address.
