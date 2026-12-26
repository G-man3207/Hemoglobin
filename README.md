<h1><img src="docs/assets/hero.svg" alt="Hemoglobin"></h1>

A web browser written from scratch in [Blood](https://blood-lang.org), for Linux. The command is `hemo`.

Nothing in it comes from another browser: the HTML and CSS engines, layout, fonts, painting, JavaScript, WebAssembly, the video decoders, the network code and the window are our own. It builds to one program of about 23 MB that needs nothing but the C library.

It is made for people and for agents. People get a small, quiet window. Agents get any page as short text, and act on it with commands that say what they changed.

<img src="docs/assets/readers.png" alt="A to-do list in the Hemoglobin window, next to the same page as the text that hemo snapshot prints and the changes that a click answers with.">

**It is young.** Many sites work, some don't, and nobody has audited its security. Don't do your banking in it yet.

## Build

Needs [Blood](https://blood-lang.org) 0.0.23; `workspace.blood` picks the version.

    blood pkg fetch
    blood build hemo.main --lto thin -o ./hemo

`tools/appimage.py` makes an AppImage of 12 MB instead, which also runs on older systems: any with glibc 2.34, such as Ubuntu 22.04. Both need a processor with AVX2.

GNOME knows an app and its icon only by a desktop file. With `hemo` in the `PATH`:

    install -Dm644 packaging/hemoglobin.desktop -t ~/.local/share/applications
    install -Dm644 brand/icon.svg ~/.local/share/icons/hicolor/scalable/apps/hemoglobin.svg

## Browse

    ./hemo                          # opens a window
    ./hemo news.ycombinator.com

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/window-dark.png">
    <img src="docs/assets/window-light.png" alt="An empty tab in the Hemoglobin window: the logo, the address bar in the middle, and below it five sites that the user often goes to.">
</picture>

An empty tab lists where you often go, and after a start it can bring back the tabs of the last time. It is drawn by the window, so no website can open or read it. PDF files open like pages, and what you print shows as sheets first. Searches go to DuckDuckGo, or wherever you choose in the menu. A private window (`hemo --private`) keeps nothing but downloads and bookmarks. The button at the front of the address says what a site keeps on your computer, and deletes it. A site that wants to show notifications or to see what you copied has to ask, and the same button takes that back. Files and text from other programs can be dropped on pages, and the middle button pastes what was selected last. Input methods for Chinese, Japanese and Korean work through IBus or Fcitx. The window speaks both Wayland and X11 by itself: under Wayland it is sharp at any scale, also when it moves to another screen, and draws its own frame where the desktop draws none; `HEMO_X11=1` takes the X server all the same.

`Ctrl+L` address, `Ctrl+T` new tab, `Ctrl+W` close, `Ctrl+Shift+T` open it again, `Ctrl+Shift+N` private window, `Ctrl+F` find, `Ctrl+D` bookmark, `Ctrl` with `+` and `-` zoom, `Alt+Left` back, `F5` reload, `F11` full screen, `Ctrl+P` print, `Ctrl+S` save, `Ctrl+O` open a file, `Ctrl+H` history, `Ctrl+J` downloads, `Ctrl+Shift+Delete` clear history and data.

## Test with it

Every command prints what an agent, or a person at a terminal, wants to know next:

    $ hemo open localhost:3000 then fill "#new" "Buy bread" then press Enter
    > open localhost:3000
    Todos  http://localhost:3000/

    main:
      heading 1 "Todos"
      form:
        textbox "What needs doing?" e1
        button "Add" e2
      2 left

    > fill #new
    ~ textbox "What needs doing?" e1 = "Buy bread"

    > press Enter
    ~ textbox "What needs doing?" e1
    + checkbox "Buy bread" e3
    ~ 3 left (was 2)
    sent: POST /api/todos 201

- Answers tell what is new since the last one: `+` came, `-` went, and `~` is different now, also in frames and in the page around a frame. Of a page that you come back to, or load again, only what is different is told; `snapshot` shows all of it. Where the focus went is told when it isn't where the command was, and what showed only until an answer came as `meanwhile: Loading…`. Of long lists only the first lines and the last one are told.
- `e1` is a reference. It never means another thing later, and stays when the page makes the same thing anew. Commands also take a name or a text as answers have it, such as `Add` or `'button "Add"'`, a CSS selector, or a point of a screenshot such as `120,300`. What the page doesn't have they look for in its frames.
- What looks like the row of a table is told as one, whatever it is made of: `row: Tea | 2 € | button "Pay" e7`. So are short items of lists, and boxes of one kind: `item: Tea | 4.5 of 5`.
- Actions go the way of a real mouse and keyboard. What a person couldn't click, because it is hidden, disabled or covered, is refused with the reason.
- `--size 390x844@3 --touch` makes it a phone: pages are as wide as their `<meta name=viewport>` asks for, clicks are taps, and `drag` swipes. `resize` changes that later.
- Lines with `!` say what went wrong meanwhile: errors in the console, failed requests with what the server said, those that got no answer yet, a lost focus, a page that scrolls sideways, dialogs, crashes. The exit status is 1 when a step failed.
- `hemo audit` finds what the text can't show: things that are covered, out of reach, cut off, hard to read, too small, broken or without a name. `hemo resize 390x844 --touch then audit` does it for a phone.
- `hemo network /api` shows what was sent there and what came back, and the messages of a WebSocket. `hemo network slow 8000 /api` has the answers from there come 8 s later, to look at the page while it waits, and `hemo network fail /api` none at all, until `hemo network ok`. `hemo location America/New_York then reload` shows the page as people there see it.
- The first command starts a browser in the background, and the next ones use it. `--once` leaves nothing running, for scripts and CI. `--session NAME` keeps several apart.
- `hemo open URL then pdf page.pdf` prints, with what `@media print` and `@page` say.
- A PDF file is a page, too: `snapshot` gives its text and links, page by page, and `pdf` saves the file itself.
- `hemo mcp` offers the same over MCP. `hemo help` lists all commands.

### With Playwright, Puppeteer, Selenium or WebdriverIO

Existing test suites run as they are. Playwright and Puppeteer start `hemo` themselves, the way they start browsers that speak [WebDriver BiDi](https://w3c.github.io/webdriver-bidi/):

    use: { browserName: 'firefox', channel: 'moz-firefox', launchOptions: { executablePath: './hemo' } }    // playwright.config.js
    puppeteer.launch({ browser: 'firefox', executablePath: './hemo' })

Suites for [WebDriver](https://w3c.github.io/webdriver/) need a driver, and `hemo` as their `browserName`:

    ./hemo driver                   # http://127.0.0.1:4444

    options = ArgOptions()          # selenium.webdriver.common.options
    options.set_capability("browserName", "hemo")
    driver = webdriver.Remote("http://127.0.0.1:4444", options=options)

The driver takes BiDi, too, at `ws://127.0.0.1:4444/session`.

- Every session is a browser of its own, with its own cookies, so suites can run side by side.
- `hemo:options` can have `window` (true shows one), `width`, `height`, `scale`, `dark` and `touch`.
- `acceptInsecureCerts` and `ignoreHTTPSErrors` count for servers on this computer. From elsewhere pages with bad certificates never open.
- Only programs on this computer can connect, and no website can.
- Of BiDi, screencasts, extensions, `setBypassCSP` and the emulation of forced colours, scrollbars, text layout and the viewport tag are missing, and a new window is a new tab.
- Playwright and Puppeteer can't do everything over BiDi yet, whatever the browser. In Playwright touch, `postData()` of requests, `emulateMedia` for more than the colour scheme and transparent screenshots are missing, in Puppeteer `resourceType()`, `emulateMediaFeatures()`, `metrics()` and `accessibility`.

## Plugins

A plugin is a folder in `~/.config/hemo/plugins` with a `plugin.json` that says which pages and requests it is about. `page.js` runs in those pages. `main.js` runs on its own and gets `hemo`: `hemo.command(name, help, f)` adds a command to the command line, to MCP and to the window at once, and `hemo.on('request', f)` can block or redirect requests. `plugin/plugins.blood` has the details.

One to use and to learn from is `plugin/examples/blocker`: copied there, it keeps out ads and trackers.

## How it is built

<img src="docs/assets/processes.svg" alt="Pages, frames and workers each run in a sealed process and only exchange messages with the browser process, which alone reaches the network, files and the window.">

- **One process per document.** A page runs in a process that can't open files, connect to anything or start programs: after it starts, the kernel refuses all of that. It only exchanges messages with the browser process, and `engine/page/protocol.blood` is all it can say. Workers and frames of other websites get processes of their own; frames of the same website share one, as their scripts reach into each other.
- **The browser process trusts no page.** Cookies, origins, CORS and storage are enforced there, by what it knows itself.
- **The engine can't reach the system either.** The package `engine` has no capabilities, and the compiler checks that.
- **No JIT**, so no memory is ever both written by a page and run as code.
- The interface of the window is itself a page, drawn by the engine.
- The user agent starts like Chrome's and ends with `Hemoglobin/0.1`: many sites turn away names they don't know, or send them old fonts. `navigator.vendor` and `productSub` are what the HTML standard asks of browsers with such a name. Nothing else pretends to be Chrome.

`AGENTS.md` has the map of the code and the rules for changing it.

## What it lacks

- A second window: where other browsers open one, this one opens a tab.
- Extensions of other browsers.
- A place for passwords, forms that fill themselves in, and a check of what you spell.
- A graphics card: WebGL is drawn by the processor, in the process of the page.
- Calls (WebRTC), the camera and the microphone, and films with copy protection.
- More than one core for programs with threads. Workers can share memory with their page, in WebAssembly as well, if the website keeps itself apart from others as Chrome wants it (`Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy`), but such workers take turns with it in one process. Other workers run at the same time.
- Dates before the time zones of today: `Temporal` and `Intl` know only the rules that hold now, and `Temporal` no calendars but `iso8601`, `gregory`, `buddhist` and `persian`.
- In PDF files: filling in forms.
- Dictionaries: `hyphens: auto` divides no words, and lines in Thai, Lao, Khmer and Burmese end between syllables, not always between words.
- An audit of its TLS by somebody outside the project: version 1.3 is Blood's own package, and 1.2, for servers that have nothing newer, is `net/older.blood`.
- HTTP/3; requests go over HTTP/2 and HTTP/1.1.

## License

Hemoglobin is free software under the [GNU General Public License, version 3](LICENSE).

Its data about characters and languages comes from Unicode, under the [Unicode License](UNICODE-LICENSE.txt).
