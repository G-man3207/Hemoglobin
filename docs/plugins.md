# Write a plugin in ten minutes

A plugin is a folder with up to three files. Nothing is built or packed, and nobody has to approve it.

| File | |
|---|---|
| `plugin.json` | What it is called and what it may do. Always there |
| `page.css` | How pages look |
| `main.js` | What it does |

## Minute 1: a style

`wide-wikipedia/plugin.json`:

    {
        "api": 1,
        "name": "Wide Wikipedia",
        "about": "The text of Wikipedia as wide as the window",
        "pages": ["*.wikipedia.org"]
    }

`wide-wikipedia/page.css`, which is weaker than the page itself, so say `!important`:

    .mw-page-container, .mw-content-container { max-width: none !important }

Try it:

    hemo --plugin ./wide-wikipedia https://en.wikipedia.org/wiki/Blood

## Minute 3: a key

`main.js` runs on its own, apart from all pages. It hears of each page that `pages` allows, and asks for what it wants to know or to do there. This one makes films faster with `]`:

    hemo.on('page', p => {
        p.on('key', ']', async () => {
            const film = await p.film()
            if (film) p.film({ rate: film.rate + 0.25 })
        })
    })

With `"pages": ["*"]` it does so on all websites. Name only those that you need: whoever adds your plugin reads that list.

## Minute 6: a command

    hemo.command('shout', 'The words that you selected, louder', ({ selection }) => selection.toUpperCase())

and in `plugin.json`, instead of `pages`:

    "commands": { "shout": "The words that you selected, louder" }

That is one line in the menu of the right mouse button and an entry in the address bar. With `hemo --plugin ./shout shout` it is a command at a terminal as well, and `hemo --plugin ./shout mcp` gives it to an agent as a tool. A command gets the selected words without any `pages`. What it answers is shown to the user, who can copy it.

## Minute 9: give it to others

Put the folder on GitHub, or on any `https:` server. Whoever opens its `plugin.json` in Hemoglobin sees above the page that this is a plugin, and what it may do. At a terminal it is one line:

    hemo plugin add you/wide-wikipedia
    hemo plugin add https://github.com/you/plugins/tree/main/wide-wikipedia
    hemo plugin add https://example.com/wide-wikipedia/plugin.json

This asks in the window that you have open. Only there can you say yes.

What they get is a copy of this very commit. You can't change it any more. Once a day the browser looks for a newer one, and Settings offer that, with what is different. Give your repository the topic `hemoglobin-plugin`, so that others find it.

## What it may do

It may do what stands in `plugin.json`, and nothing else. Each key is a sentence in the question that people read before they say yes.

| Key | |
|---|---|
| `pages` | Hosts whose pages it may read and change: `example.com`, `*.example.com`, or `*` for all |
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
    p.click(el), p.fill(el, text)               as a person does it
    p.film(), p.film({ rate, time, paused })    the film or song that somebody means

`p.put` gives `{ show(html), remove(), on, read }`. Its HTML can have `<style>`, buttons, fields, tables and simple drawings. It loads nothing, and has no scripts, links or frames: hear of a click with `on`, and use `hemo.open`.

## What it can't do

- **Read a password**, a code or the number of a card. Such fields have the value `null`.
- **Hold a part of the page.** An `el` is only a name for it, good for `click`, `fill` and `put`. So nothing of the page can reach your code, nor yours the page.
- **Load anything**: no picture, no font, no script from elsewhere. An address can carry away what the plugin has read.
- **Take a click by surprise.** One on what `p.put` shows counts once that has been in sight at the same place for half a second.

## While you write

- `hemo --plugin DIR` starts Hemoglobin with it, and [`plugin/examples`](../plugin/examples) has five to learn from, and to copy.
- What goes wrong in `main.js` stands in Settings, below the plugin's name.
- **A folder without `"api": 1` is one of your own** and may do everything that you may, with `hemo.run` for every command of the browser. It can't be added from an address.
