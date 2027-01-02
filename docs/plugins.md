# Write a plugin in ten minutes

A plugin is a folder with up to five files. Nothing is built or packed, and nobody has to approve it.

| File | |
|---|---|
| `plugin.json` | What it is called and what it may do. Always there |
| `page.css` | How pages look |
| `main.js` | What it does |
| `icon.svg` | A picture for the button of a panel, instead of the first letter of the name |
| `icon-on.svg` | The picture when the button is on. Needs `icon.svg`. See `hemo.button` |

The next four are plugins of their own, each in a new folder.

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

The larger the window, the more you see of it. The plugin stays until you quit. After a change, quit and start again. To keep your own window open, try it in a separate browser:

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

It is a command at a terminal as well. Nothing is selected there, and the words behind it come as `args`: `hemo --once --plugin ./shout shout hello` answers "HELLO". With `hemo --plugin ./shout mcp` an agent finds it among its `commands` and calls it with `do {"steps": [["shout", "hello"]]}`.

By default a terminal command uses a browser of its own, not your usual window. Without `--once` it stays in the background. Give it a name with `hemo --session loud --plugin ./shout shout hello`. Repeat `--plugin ./shout` so Hemoglobin knows you mean the command, not the folder. It only loads the plugin at startup, so before trying a change run `hemo --session loud quit`.

## Minute 8: a panel

Make a folder `little-note`, and in it `plugin.json`:

    {
        "api": 1,
        "name": "Little note",
        "about": "Keep a line for later",
        "panel": "Write or copy a note"
    }

and `main.js`:

    hemo.on('panel', async p => {
        const note = await p.put('<label>Note <input></label> <button>Copy</button>')
        if (hemo.kept) await note.fill('input', hemo.kept)
        note.on('input', 'input', ({ value }) => hemo.keep(value))
        note.on('click', 'button', async () => {
            if (hemo.kept) await hemo.copy(hemo.kept)
            p.close()
        })
    })

Start `hemo --session note --plugin ./little-note`. Click the L beside the menu. If there isn't room for it, choose "Open Little note" in the menu instead. Type a line, press `Escape` and open it again. The panel is new, but the line is still there. Click "Copy" and paste it somewhere.

The window puts the plugin's name above the panel. With `--plugin` the note lasts until you quit. To keep it for next time, add the plugin by its address as below.

In `note.on('input', 'input', …)` the first `input` is the event and the second says which fields to listen to. [Notes](../plugin/examples/notes/main.js) keeps more than one note, lists those for the current website first and searches as you type.

To try the panel with tabs at the side, quit and start `hemo --plugin ./little-note` without `--session`. In a wide window press `Ctrl+Shift+S` (`Shift+Command+S` on a Mac). Look for the L at the side or "Open Little note" in the menu.

## Minute 9: give it to others

Put the folder on GitHub or on an `https:` server. The files can be at most 1 MiB together, each icon at most 256 KiB. For missing files such as `page.css` the server should answer `404`.

One link in your README is all that people need. On GitHub it leads to the file itself, behind "Raw":

    [Add to Hemoglobin](https://raw.githubusercontent.com/you/shout/HEAD/plugin.json)
    [Add to Hemoglobin](https://raw.githubusercontent.com/you/plugins/HEAD/shout/plugin.json)
    [Add to Hemoglobin](https://example.com/shout/plugin.json)

The first is for a repository that is the plugin, the second for one with a folder for each. Open the link in Hemoglobin and you'll see a page with the name of your plugin, its picture if it has a panel, and its "about". Choose "Add to Hemoglobin" to see what it may do. You can then choose "Read its files" before you say "No" or "Add".

Whoever only knows its name writes `you/shout`, or that address, in Settings, "Plugins", and presses "Look at it". At a terminal it is one line, and the question comes in the window that is open:

    hemo plugin add you/shout

To see the question before anybody else does, run `python3 -m http.server --bind 127.0.0.1` in the folder `shout` and open `http://localhost:8000/plugin.json`. On macOS 26 the system first asks whether Python may find devices on local networks: the page comes once you have answered, and either answer will do.

Whoever adds it gets a copy. Hemoglobin checks for newer files at most once a day while the plugin and "Say when there is a newer version" are on. To check now, reopen `plugin.json` and choose "Look for a newer one".

In Settings, "Plugins", the button beside the name says "Update…" instead of "Change" when there's a newer copy. Open that menu and choose "Update…" to see what's new before you decide. The same menu has "Turn off" and "Remove, with what it kept". To bring the plugin and its data back, choose "Undo" while the notice is there.

Give your repository the topic `hemoglobin-plugin`, so that others find it.

## What it may do

It may do only what stands in `plugin.json`. Before people say yes, they read what that means, such as "Read and change pages on example.com and do anything you can do there".

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/add-dark.webp">
    <img src="assets/add-light.webp" alt="Before adding Link keys, Hemoglobin asks whether to let it read and change pages on all websites. You can read its files first.">
</picture>

| Key | |
|---|---|
| `pages` | Hosts whose pages it may read and change: `example.com`, `*.example.com`, or `*` for all. One with a port needs that: `localhost:8000` |
| `commands` | Commands by their names, each with a line that says what it does |
| `panel` | What the button opens, in a few words. When you open it, the plugin learns the address of the page in front of you, even without `pages` |
| `talks_to` | Hosts that its `fetch` and `hemo.open` reach. Without this they reach nobody |
| `requests` | Hosts whose requests it hears of, and may stop. Never together with `pages` or `talks_to` |

## All that `hemo` has

    hemo.on('page', p => ..)                    each page of `pages`, also those that are open already
    hemo.on('panel', p => ..)                   a new, empty panel each time somebody opens it
    hemo.command(name, help, f)                 f({ selection, args }) gives the answer: text, or whatever JSON can hold
    hemo.on('request', f)                       f({ url, method, kind, page }); { block: true } stops it, { redirect: url } asks for the same address without some parts of its query
    hemo.kept, hemo.keep(value)                 one value that stays, up to 1 MiB of JSON. With `--plugin` it goes with the browser
    hemo.button({ on, title })                  with a `panel`: whether its button is on, and what it says at the mouse, up to 80 characters
    fetch(url, { method, headers, body })       only to `talks_to`: GET, POST, PUT, PATCH or DELETE, with headers of yours, such as `authorization`, and without cookies
    fetch(url, { signal })                      stop it with an AbortController, or use `signal: AbortSignal.timeout(10_000)` for a ten-second timeout

A variable at the top of `main.js` lives on when the panel closes, but not when you turn the plugin off or quit. What an installed plugin saves with `hemo.keep` is readable in your profile. Don't keep passwords or keys there in plain text. If you need to save a secret, encrypt it first with `crypto.subtle`. Keep the encryption key only in a variable. You'll need it again when the plugin starts next time.

A button that is on shows `icon-on.svg`: `hemo.button({ on: true, title: 'Connected to Stockholm' })`. The name of the plugin always stands before the title. `hemo.button()` makes it as it was, and so does a new start, so say it again at the top of `main.js` if it is still true.

Never answer a command with a password: whoever asked, even an agent, gets the answer, and other programs can read what `hemo.copy` puts on the clipboard.

[Explain](../plugin/examples/explain/main.js) sends JSON with `fetch`, checks `answer.ok` and `answer.status` and reads `await answer.json()`. You also have `URL`, `URLSearchParams`, `TextEncoder`, `TextDecoder`, `atob`, `btoa`, `crypto.getRandomValues`, `crypto.subtle`, `AbortSignal`, `setTimeout` and `WebAssembly`.

While a command runs or within five seconds of a click or key that your `p.on` heard, these work too, even after an `await`:

    hemo.open(url)                              a tab, also only at `talks_to`
    hemo.copy(text)
    hemo.save(name, text)                       a file in Downloads

On a page, and in a panel for what you put there:

    p.url, p.inFrame
    p.read(selector, ...what)                   [{ el, .. }] with `text`, `html`, `value`, `box`, `seen` or any attribute
    p.put(html, { after: el })                  shows something of yours there, or `before` or `inside` an element, or over the page
    p.on('click', selector, f)                  what people do. Also 'key' with the name of a key, and 'appears' with a selector
    p.on('input', selector, f)                  f({ el, value }) when somebody types or chooses, not when you call `fill`
    p.on(what, name, f, { stops: true })        keeps a click or key from the page. Each `on` gives a function that ends it
    p.click(el), p.fill(el, text)               as a person does it
    p.film(), p.film({ rate, time, paused })    the film or song that somebody means

In a panel, `p.url` is the address of the website in front when the panel opened, or `''` if there is none, the tab belongs to an agent or the plugin is off there. `p.page` is that page if `pages` lets the plugin read it, otherwise `null`. `p.close()` closes the panel.

If `p.page` has a field with the ID `title`, fill it like this: `const [field] = await p.page.read('#title'); await p.page.fill(field, 'Summer')`.

The first text field gets the keyboard. `p.on('key', 'Enter', f)` works even while somebody types there. In a panel you type dates: there are no date or colour pickers, and the right mouse button opens no menu.

`const part = await p.put(html)` adds to the panel, or shows something over a page. `part.read`, `part.on`, `part.click` and `part.fill` work just within it. `part.show(html)` changes it, keeping the cursor and typed text in a field that stays the same. Listeners set with `part.on` keep working. `part.remove()` takes it away.

The HTML can have `<style>`, buttons, fields, tables and simple drawings. In a panel, buttons and fields look like those of the window, light and dark, until your `<style>` says otherwise. It loads nothing and has no scripts, links or frames: hear of a click with `on`, and use `hemo.open`. Don't put it inside a text that people edit: the website would save it with the text.

## What it can't do

- **Read a password**, a code or the number of a card on a website. Such fields have the value `null`. In its own panel a plugin can read even what you type in a password field.
- **Hold a part of the page.** An `el` is only a name for it, good for `click`, `fill` and `put`. So nothing of the page can reach your code, nor yours the page.
- **Load anything**: no picture, no font, no script from elsewhere. An address can carry away what the plugin has read.
- **Take a click by surprise.** On a website, a click on what `p.put` shows counts once it has been in sight at the same place for half a second. In the panel it counts at once.

## While you write

- `hemo --plugin DIR` starts Hemoglobin with it, and [`plugin/examples`](../plugin/examples) has six to learn from, and to copy.
- What goes wrong in `main.js` stands in Settings, below the plugin's name, but not "The page is gone": that comes when somebody leaves a page while you ask something of it.
- **A folder without `"api"` in `plugin.json` is one of your own** and may do everything that you may, with `hemo.run` for every command of the browser. It can't be added from an address.
