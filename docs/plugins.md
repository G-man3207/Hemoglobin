# Write a plugin in ten minutes

A plugin is a folder with up to five files. Nothing is built or packed. [Install Hemoglobin](../README.md#install) and try `hemo --version` in a new terminal.

| File | |
|---|---|
| `plugin.json` | What it is called and what it may do. Always there |
| `page.css` | How pages look |
| `main.js` | What it does |
| `icon.svg` | A picture for the button of a panel, instead of the first letter of the name |
| `icon-on.svg` | The picture when the button is on. Needs `icon.svg`. See `hemo.button` |

Pick one of the four examples. Make a folder for it and save the files in it as plain UTF-8 text. Run `hemo` from the folder **above** it.

Before trying a plugin in a window, quit Hemoglobin. To keep your usual window open instead, start a separate one with `--session try` before `--plugin`. Quit between examples and after changing a file.

Keep `"api": 1` in `plugin.json`. Without `"api"` a folder is one of your own: it may do everything you may, with `hemo.run` for every command of the browser. It can't be added from an address.

## Minute 1: a command

Make a folder `shout`, and in it `plugin.json`:

    {
        "api": 1,
        "name": "Shout",
        "about": "Says it louder",
        "commands": { "shout": "The words that you selected, louder" }
    }

and `main.js`:

    hemo.command('shout', 'The words that you selected, louder', ({ selection, args }) => (selection || args.join(' ')).toUpperCase())

Try it at the terminal:

    hemo --once --plugin ./shout shout hello

The answer is `"HELLO"`. Nothing is selected at a terminal, so the command takes the words after `shout` as `args`. `--once` closes the browser when the command ends.

Now start `hemo --plugin ./shout https://example.com`. Select some words, right-click and choose "The words that you selected, louder". Or type `louder` in the address bar and choose the command, not the search. You can copy the answer. A command gets the selected words without any `pages`.

## Minute 3: a style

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

Start Hemoglobin with the plugin:

    hemo --plugin ./wide-wikipedia https://en.wikipedia.org/wiki/Blood

Make the window wider. The article now grows with it.

## Minute 6: a key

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

Run `hemo --plugin ./faster` and start a film on a website that doesn't use `]` itself. Press `]` once to go from normal speed to 1.25×. [Film speed](../plugin/examples/film-speed/main.js) also slows a film down and shows the speed on the screen.

`"*"` means all websites. Name only those that you need: whoever adds your plugin reads that list.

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

The window puts the plugin's name above the panel. When you quit a `--plugin` trial, the note goes away. To keep it for next time, add Little note by its address instead.

In `note.on('input', 'input', …)` the first `input` is the event and the second says which fields to listen to. [Notes](../plugin/examples/notes/main.js) keeps more than one note, lists those for the current website first and searches as you type.

To try the panel with tabs at the side, quit and start `hemo --plugin ./little-note` without `--session`. In a wide window press `Ctrl+Shift+S` (`Shift+Command+S` on a Mac). Look for the L at the side or "Open Little note" in the menu.

## Minute 9: give it to others

Try it on your own computer first. In the folder with `plugin.json` (for example `shout`), run:

    python3 -m http.server --bind 127.0.0.1

Leave it running and open `http://localhost:8000/plugin.json` in an ordinary Hemoglobin window. On macOS 26, answer the question about Python finding devices on local networks. Either answer will do.

The page shows the plugin's name, its picture if it has a panel, and its "about". Choose "Add to Hemoglobin" to see what it may do. You can choose "Read its files" before you say "No" or "Add". Press `Ctrl+C` in the terminal to stop the server.

To share the plugin, put its folder on GitHub or on an `https:` server. The files can be at most 1 MiB together, each icon at most 256 KiB. For missing files such as `page.css` the server should answer `404`.

Put **one** of these links in your README. On GitHub it leads to the file itself, behind "Raw":

    [Add to Hemoglobin](https://raw.githubusercontent.com/you/shout/HEAD/plugin.json)
    [Add to Hemoglobin](https://raw.githubusercontent.com/you/plugins/HEAD/shout/plugin.json)
    [Add to Hemoglobin](https://example.com/shout/plugin.json)

The first is for a repository that is the plugin, the second for one with a folder for each plugin, the third for your own server.

In Settings under Plugins, enter the address of `plugin.json` and press "Look at it". For the first link you can also enter `you/shout`, the GitHub owner and repository, not the plugin's display name. From a terminal this asks the same question in the open window:

    hemo plugin add you/shout

Whoever adds it gets a copy. Hemoglobin checks for newer files at most once a day while the plugin and "Say when there is a newer version" are on. To check now, reopen `plugin.json` and choose "Look for a newer one".

In Settings, "Plugins", the button beside the name says "Update…" instead of "Change" when there's a newer copy. Open that menu and choose "Update…" to see what's new before you decide. The same menu has "Turn off" and "Remove, with what it kept". To bring the plugin and its data back, choose "Undo" while the notice is there.

Give your repository the topic `hemoglobin-plugin`, so that others find it.

## While you write

- [`plugin/examples`](../plugin/examples) has six plugins to learn from and to copy. Try one with `hemo --plugin DIR`, where `DIR` is the folder with `plugin.json`.
- What goes wrong in `main.js` stands in Settings, below the plugin's name, but not "The page is gone": that comes when somebody leaves a page while you ask something of it.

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

### Commands and storage

    hemo.on('page', p => ..)                    each page of `pages`, also those that are open already
    hemo.on('panel', p => ..)                   a new, empty panel each time somebody opens it
    hemo.command(name, help, f)                 f({ selection, args }) gives the answer: text, or whatever JSON can hold
    hemo.on('request', f)                       f({ url, method, kind, page }); { block: true } stops it, { redirect: url } asks for the same address without some parts of its query
    hemo.kept, hemo.keep(value)                 one value of up to 1 MiB of JSON
    hemo.button({ on, title })                  with a `panel`: whether its button is on, and what it says at the mouse, up to 80 characters
    fetch(url, { method, headers, body })       only to `talks_to`: GET, POST, PUT, PATCH or DELETE, with headers of yours, such as `authorization`, and without cookies
    fetch(url, { signal })                      stop it with an AbortController, or use `signal: AbortSignal.timeout(10_000)` for a ten-second timeout

A command has two minutes to answer, 30 seconds when an agent calls it. With `hemo --plugin ./shout mcp` an agent finds it among its `commands` and calls it with `do {"steps": [["shout", "hello"]]}`.

By default a terminal command uses a browser of its own, not your usual window. Without `--once` it stays in the background. Give it a name with `hemo --session loud --plugin ./shout shout hello`. Repeat `--plugin ./shout` so Hemoglobin knows you mean the command, not the folder. It only loads the plugin at startup, so before trying a change run `hemo --session loud quit`.

A variable at the top of `main.js` lives on when the panel closes, but not when you turn the plugin off or quit. What an installed plugin saves with `hemo.keep` is readable in your profile. Don't keep passwords or keys there in plain text. If you need to save a secret, encrypt it first with `crypto.subtle`. Keep the encryption key only in a variable. You'll need it again when the plugin starts next time.

A button that is on shows `icon-on.svg`: `hemo.button({ on: true, title: 'Connected to Stockholm' })`. The name of the plugin always stands before the title. `hemo.button()` makes it as it was, and so does a new start, so say it again at the top of `main.js` if it is still true.

Never answer a command with a password: whoever asked, even an agent, gets the answer, and other programs can read what `hemo.copy` puts on the clipboard.

[Explain](../plugin/examples/explain/main.js) sends JSON with `fetch`, checks `answer.ok` and `answer.status` and reads `await answer.json()`. You also have `URL`, `URLSearchParams`, `TextEncoder`, `TextDecoder`, `atob`, `btoa`, `crypto.getRandomValues`, `crypto.subtle`, `AbortSignal`, `setTimeout` and `WebAssembly`.

### After a click or key

These work while a command runs or within five seconds of a click or key that your `p.on` heard, even after an `await`:

    hemo.open(url)                              a tab, also only at `talks_to`
    hemo.copy(text)
    hemo.save(name, text)                       a file in Downloads

### Pages

On a page, and in a panel for what you put there:

    p.url, p.inFrame
    p.read(selector, ...what)                   [{ el, .. }] with `text`, `html`, `value`, `box`, `seen` or any attribute
    p.put(html, { after: el })                  shows something of yours there, or `before` or `inside` an element, or over the page
    p.on('click', selector, f)                  what people do. Also 'key' with the name of a key, and 'appears' with a selector
    p.on('input', selector, f)                  f({ el, value }) when somebody types or chooses, not when you call `fill`
    p.on(what, name, f, { stops: true })        keeps a click or key from the page. Each `on` gives a function that ends it
    p.click(el), p.fill(el, text)               as a person does it
    p.film(), p.film({ rate, time, paused })    the film or song that somebody means

### Panels

In a panel, `p.url` is the address of the website in front when the panel opened, or `''` if there is none, the tab belongs to an agent or the plugin is off there. `p.page` is that page if `pages` lets the plugin read it, otherwise `null`. `p.close()` closes the panel.

If `p.page` has a field with the ID `title`, fill it like this: `const [field] = await p.page.read('#title'); await p.page.fill(field, 'Summer')`.

The first text field gets the keyboard. `p.on('key', 'Enter', f)` works even while somebody types there. In a panel you type dates: there are no date or colour pickers, and the right mouse button opens no menu.

`const part = await p.put(html)` adds to the panel, or shows something over a page. `part.read`, `part.on`, `part.click` and `part.fill` work just within it. `part.show(html)` changes it, keeping the cursor and typed text in a field that stays the same. Listeners set with `part.on` keep working. `part.remove()` takes it away.

The HTML you put on a page or in a panel can have `<style>`, buttons, fields, tables and simple drawings. In a panel, buttons and fields look like those of the window, light and dark, until your `<style>` says otherwise. It can't load pictures, fonts or scripts: an address can carry away what the plugin has read. It has no links or frames. Hear of a click with `on` and use `hemo.open`. Don't put it inside text that people edit: the website would save it with the text.

## What it can't do

- **Read a password**, a code or the number of a card on a website. Such fields have the value `null`. In its own panel a plugin can read even what you type in a password field.
- **Hold a part of the page.** An `el` is only a name for it, good for `click`, `fill` and `put`. So nothing of the page can reach your code, nor yours the page.
- **Take a click by surprise.** On a website, a click on what `p.put` shows counts once it has been in sight at the same place for half a second. In the panel it counts at once.
