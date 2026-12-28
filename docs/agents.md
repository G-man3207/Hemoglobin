# For agents and test suites

[The README](../README.md#test-with-it) shows what a first command looks like. This is the rest, and `hemo help` lists all commands.

## Commands and their answers

- Commands wait until the page is at rest. If a new page has nothing to read or click but something is still on its way, it gets up to 5 s more. Where scripts only draw, as in a game, the page says `canvas`, and `screenshot` shows it. `wait Saved 20000` waits longer for a text or a target, and `wait 8000` for 8 s. If a timer that a command led to goes off in the next 3 s, the answer says so: wait for what you expect then, as with `wait '[role=alert]' 2000`. Later ones can still change the page, too.
- Answers tell what is new since the last one: `+` came, `-` went, and `~` is different now, also in frames and in the page around a frame. `sent:` and `copied:` say what went to the server and to the clipboard. Of a page that you come back to, or load again, only what is different is told, and `As before in tab 2 at /list?page=1` says so if it was like that elsewhere; `snapshot` shows all of it. The address of a page is told unless it is the very one that you opened. Where the focus went is told when it isn't where the command was, and what showed only until an answer came as `meanwhile: Loading…`. Of long lists only the first lines and the last one are told.
- `e1` is a reference. It never means another thing later, and stays when the page makes the same thing anew. Commands also take a name or a text as answers have it, such as `Add` or `'button "Add"'`, a CSS selector, or a point of a screenshot such as `120,300`. `'dialog "Your cart" button "Remove"'` is a thing in another one. A name is looked for in the frames, too. If it fits several things equally well, nothing is done, and the answer has each of them with its reference and what it is in.
- What looks like the row of a table is told as one, whatever it is made of: `row: Tea | 2 € | button "Pay" e7`. So are short items of lists, and boxes of one kind: `item: Tea | 4.5 of 5`.
- Actions go the way of a real mouse and keyboard. What a person couldn't click, because it is hidden, disabled or covered, is refused with the reason.
- `--size 390x844@3 --touch` makes it a phone: pages are as wide as their `<meta name=viewport>` asks for, clicks are taps, and `drag` swipes. `resize` changes that later.
- Lines with `!` say what went wrong meanwhile or needs a look, which need not be the command itself: errors in the console, failed requests with what the server said, those that got no answer yet, a lost focus, a page that scrolls sideways, dialogs, crashes. The exit status is 1 when a step failed.
- `hemo audit` finds what the text can't show: things covered, out of reach, cut off, hard to read, too small, broken or without a name. It also checks for words missing from a button's name and limits on zoom. `hemo resize 390x844 --touch then audit` tries a phone.
- `hemo styles e5` says why something looks as it does: its box, the CSS rules that apply to it, the strongest first, each with its file, line, layer and conditions, and what it inherits from what. `(lost)` stands behind what others decide, and typing errors and custom properties that nobody sets are named. `hemo styles e5 all` adds the computed values.

      e5 <button class="btn primary">
      120 x 36 at 40,300: content 88 x 20, padding 8 16, margin 0 8 0 0; display inline-flex

      .primary { background: var(--accent) } (/app.css:12:1)
      .btn (/app.css:3:1, @layer base)
        padding: 8px 16px
        background: silver (lost)
      browser: text-align: center; cursor: default

      from e1 <html>
        :root { --accent: tomato } (/theme.css:1:1)

- In `eval`, `$('p')` finds the first element and `$$('p')` an array of all, unless the page calls something else so.
- The developer tools of the window (`F12`) show people the same as these commands. What somebody picked there is `picked` as a target, as in `hemo styles picked`, and `$0` in `eval`, also if it is in a frame. `snapshot` says what that is.
- `hemo network /api` shows what was sent there and what came back, and the messages of a WebSocket. `hemo network slow 8000 /api` has the answers from there come 8 s later, to look at the page while it waits, and `hemo network fail /api` has none come and cuts the open connections to there, until `hemo network ok`. `hemo location America/New_York then reload` shows the page as people there see it.
- `hemo new localhost:3000 ada` opens a tab for another user, whose cookies and storage nobody else has, to see what two people do at the same time. `select 2` goes there.
- The first command starts a browser in the background, and the next ones use it. `--once` leaves nothing running, for scripts and CI. `--session NAME` keeps several apart.
- `--behind` works in the browser that you have open instead, in tabs behind its window that nobody sees: `hemo --behind open localhost:3000`. They have cookies and storage of their own, which end with them and are never written down, and no command reaches another tab. Each `--session NAME` has its own, until `hemo --behind quit` or 30 minutes without a command. With `hemo mcp` that is `window: "behind"`, until its client ends. A button in the toolbar lists these tabs: `Show` brings one into the window as it is, with its page, history and cookies, `Put behind` sends it back, and `End` closes it. While you have one in front of you, commands wait until you did nothing there for a second, and `close`, `move`, `zoom` and `resize` are yours. What you typed into fields is told as `(filled in by the user)`, and `network` leaves out what the page sent meanwhile; a script of the agent could still read it in the page.
- `hemo --behind show "Please sign in here"` asks you to do something in such a tab, and waits for 45 s, or as many milliseconds as stand behind the text. The answer is what is on the page once you gave it back. The same words again wait on without telling you twice, and after `Not now` the agent hears that you have no time.
- `hemo show "Please sign in here"` does the same for a session of its own: that gets a window, with its tabs as they are, and goes on without once you gave the tab back or closed it. `hemo show` lets you watch, until you close the window or it runs `hemo hide`. The browser of `hemo mcp` can do that, too.
- `hemo --behind --session NAME open https://mail.example --as-user` asks you for a tab there with your own sign-in. The question stands in your window for 45 s, and longer if the agent tries again; nothing loads before you agree, and after a no it is only asked in the list. The yes counts for that tab, that website and that agent, until the tab closes. Whoever leads the tab elsewhere, the agent hears only which website that is, and `open` asks you before it goes to another one. `cookies`, `login` and `network slow` don't work there, links open no tabs, and files of other websites aren't kept. It takes a name of its own, as everybody without one shares the usual one; over MCP that isn't needed.
- Nothing is blocked for you: you see ads and trackers as a website has them. Only in the tab of a user who wants none of them, and where you work as them, are they missing. `hemo --window network` says there which requests were blocked, and by which name of the list.
- In a sandbox whose only way out is a proxy, `HTTPS_PROXY`, `ALL_PROXY` and `NO_PROXY` count, and `SSL_CERT_FILE` for the certificate of a proxy that reads along. If the environment names no proxy, the settings of Windows, macOS, GNOME or Plasma count.
- `hemo open URL then pdf page.pdf` prints, with what `@media print` and `@page` say.
- A PDF file is a page, too: `snapshot` gives its text, links and form fields, page by page. `fill`, `check` and `choose` work on those fields, and `pdf` saves the file itself with what stands in them.
- `hemo mcp` offers the same over MCP. `hemo help` lists all commands.

## Playwright, Puppeteer, Selenium and WebdriverIO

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
- Passkeys and security keys are tried with [virtual authenticators](https://w3c.github.io/webauthn/#sctn-automation), as in Selenium's `add_virtual_authenticator()`.
- Only programs on this computer can connect, and no website can.
- Of BiDi, screencasts, extensions, `setBypassCSP` and the emulation of forced colours, scrollbars, text layout and the viewport tag are missing, and a new window is a new tab.
- Playwright and Puppeteer can't do everything over BiDi yet, whatever the browser. In Playwright touch, `postData()` of requests, `emulateMedia` for more than the colour scheme and transparent screenshots are missing, in Puppeteer `resourceType()`, `emulateMediaFeatures()`, `metrics()` and `accessibility`.
