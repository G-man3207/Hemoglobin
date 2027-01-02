# For agents and test suites

[The README](../README.md#test-with-it) shows a whole answer. `hemo help` lists all commands.

## Connect your agent

[Install Hemoglobin](../README.md#install) on the computer where your agent runs. Open a new terminal there and try `hemo --version`.

Your agent starts `hemo mcp` itself. It's a local server (stdio), not a web address. Started by hand, it waits silently.

| Agent | Run once at a terminal | Check in the agent |
|---|---|---|
| Claude Code | `claude mcp add --scope user hemo -- hemo mcp` | `/mcp` |
| Codex CLI | `codex mcp add hemo -- hemo mcp` | `/mcp verbose` |
| Gemini CLI | `gemini mcp add --scope user hemo hemo mcp` | `/mcp` |
| OpenCode v2 | `opencode mcp add hemo --global -- hemo mcp` | `/mcps` |

For an editor, use the file below. If the section is there already, add just the `hemo` entry.

**Cursor**, `~/.cursor/mcp.json`. Check Output → MCP Logs.

    {"mcpServers": {"hemo": {"type": "stdio", "command": "hemo", "args": ["mcp"]}}}

**VS Code with Copilot**, `~/.copilot/mcp-config.json` by default. Check MCP: List Servers → hemo → Show Output.

    {"mcpServers": {"hemo": {"type": "stdio", "command": "hemo", "args": ["mcp"], "tools": ["*"]}}}

**Zed**, `zed: open settings file`. In Settings → AI → MCP Servers, point at the dot beside `hemo`.

    {"context_servers": {"hemo": {"command": "hemo", "args": ["mcp"], "env": {}}}}

### Try the connection

Start a new chat. Ask: “Use hemo to open `data:text/html,Hello` and tell me what it says.” Look for a call to `open` and `Hello` in the answer. No window opens and no website gets a visit. The four tools are `open`, `do`, `look` and `eval`. [Sharing a tab](#in-the-browser-of-a-user) is a separate step.

### If it doesn't connect

`Failed to connect`, `DISCONNECTED` or `ENOENT`? Even if `hemo --version` works, your editor may not know `hemo`. Replace the second `hemo` (the program, not the name) with its full path. Keep `mcp` separate: without it `hemo` tries to open a window instead. For example, after `install.sh`:

    codex mcp add hemo -- "$HOME/.local/bin/hemo" mcp

- In JSON, put the full path in `command`, spaces and all, not `~` or `$HOME`. `echo "$HOME/.local/bin/hemo"` prints it after a standard install on Linux or Mac.
- From the archive, use `bin/hemo` where you unpacked it. Make an AppImage executable first. If it says `Cannot mount AppImage` (which can look like bad JSON to the agent), use `"args": ["--appimage-extract-and-run", "mcp"]` or take the archive.
- With Homebrew, `command -v hemo` gives the path. Inside the Mac app it's `Hemoglobin.app/Contents/MacOS/hemo`.
- On Windows restart the editor after installing, or get the path in PowerShell with `"$env:LOCALAPPDATA\Programs\Hemoglobin\hemo.exe"`. In JSON write each backslash twice.

Reconnect or restart your agent and try the same question again.

## The first minute

Suppose your app is running at `localhost:3000` and has an Email field and a Join button. At a terminal:

    hemo --once open localhost:3000 then fill Email ada@example.com then click Join

`--once` closes the browser when the line ends. Leave it out to inspect the result with another command. The browser then stays until you run `hemo quit`, close its last tab or leave it idle for 30 minutes. To keep several apart, give each a `--session NAME` on every command, even `quit`.

Over MCP your agent makes these two calls instead. The browser lasts as long as `hemo mcp`:

    open {"url": "localhost:3000"}
    do   {"steps": [["fill", "Email", "ada@example.com"], ["click", "Join"]]}

- Each step in `do` is a list of strings. Even numbers go in quotes: `["wait", "Saved", "5000"]`. `hemo help wait` at a terminal, or `["help", "wait"]` in `do`, explains a command. `look {"what": "snapshot", "target": "main"}` shows a part of the page, and `eval {"script": "document.title"}` runs JavaScript.
- `then` and `do` stop at the first step that fails, with exit status 1 or `isError` over MCP. Status 2 means `hemo` couldn't run the command, as when `--window` finds no window. `--json` gives a line with `ok` for each step that ran. A click can succeed even if the page throws an error (`!`), so check the result.
- Read the answer first. Commands wait for the page to settle, so there is no need for a `wait` or a `snapshot` behind each. A click can tell you of a timer due in the next 3 s, but a page can change later without warning. If you expect something, wait for it: `wait '[role=alert]' 2000` gives up after 2 s.
- `fill` replaces what a field holds, `type` adds to it, key by key. Many pages check a field only when it is left: `press Tab`. A dialog of the page is dismissed, unless `dialog accept` comes before the command that leads to it. `downloads` says where files were saved.

## What answers say

- `+` came, `-` went, `~` is different now, `=` is a word of the browser, and `!` went wrong or needs a look. Lines without a sign are on the page. One there that begins with a sign itself is in quotes, so no page can speak for the browser.
- `= sent:` and `= copied:` say what went to the server and to the clipboard, `= meanwhile: Loading…` what showed only until the page had an answer. An address is told unless it is the one that you opened, and the focus when it isn't where the command was.
- `!` stands before errors in the console, failed requests with what the server said, those that got no answer yet, a lost focus, a page that scrolls sideways, dialogs and crashes.
- What looks like the row of a table is told as one: `row: Tea | 2 € | button "Pay" e7`. So are short items of lists, and boxes of one kind: `item: Tea | 4.5 of 5`.
- Where several rows end in the same field, its name may stand once above them: `rows with textbox "Count" (required):`, then `Tea | e7 = "3"`, `Milk | e8 = "4"` and so on.
- In a series of steps, `= As asked.` means the field you named by number changed just as you asked. Over MCP several of these count as one line: `= 3 steps as asked.` Other changes, such as a new total, are told instead.
- Of a page that you saw before only what is different is told, with `= As before in tab 2 at /list?page=1` if it was like that elsewhere. `snapshot` shows the page again. Long lists are shortened, and logs to the last 20 entries. `snapshot '[role=log]'` asks for the whole log. Very long answers still have a limit.
- An empty page gets up to 5 s more if something is still on its way. Where scripts only draw, as in a game, it says `canvas`: take a `screenshot`.

## What commands act on

- `e1` is a reference in this browser. It never means another thing later, and stays when the page makes the same thing anew. Commands also take a name or a text as answers have it, such as `Add` or `'button "Add"'`, a CSS selector, or a point of a screenshot such as `120,300`. `'dialog "Your cart" button "Remove"'` is a thing in another one.
- If a name fits several things equally well, also in frames, nothing is done, and the answer has up to five of them with their references. Take one of these, and go on from that step.
- Actions go the way of a real mouse and keyboard. A click tells you if something is disabled or covered. For something hidden, asking by name may give `Nothing matches`.
- `--size 390x844@3 --touch` makes it a phone: pages are as wide as their `<meta name=viewport>` asks for, clicks are taps, and `drag` swipes. `resize` changes that later.
- `hemo new localhost:3000 ada` opens a tab for another user, whose cookies and storage nobody else has, to see what two people do at the same time. `tabs` lists all, and `select 1` goes back to the first.
- `hemo open URL then pdf page.pdf` prints, with what `@media print` and `@page` say. A PDF file is a page, too: `fill`, `check` and `choose` work on its form, and `pdf` saves the file itself with what stands in there.

## Looking for faults

- `hemo audit` finds things such as a button that's out of reach. `hemo resize 390x844 --touch then audit` tries the same page at the size of a phone.
- If the answer says `button "Join" e1`, `hemo styles e1` says why the button looks as it does: its box, the CSS rules that apply to it, the strongest first, and what it inherits. `(lost)` stands behind what others decide.

      e1 <button>Join</button>
      120 x 36 at 40,300: content 88 x 20, padding 8 16, margin 0 8 0 0; display inline-flex

      .primary { background: var(--accent) } (/app.css:12:1)
      .btn { padding: 8px 16px; background: silver (lost) } (/app.css:3:1, @layer base)

- `hemo network /api` shows what was sent there and what came back, also over a WebSocket. `network slow 8000 /api` has answers from there come 8 s later, to look at the page while it waits, and `network fail /api` none, until `network ok`.
- `hemo location America/New_York then reload` shows the page in the time zone there.
- In `eval`, `$('p')` finds the first element and `$$('p')` an array of all, unless the page calls something else so. What somebody picked in the developer tools of the window (`F12`) is `$0` there, and `picked` as a target.

## In the browser of a user

By default the agent has a browser of its own. `No page is open` can be true even with a page in front of you. `--window` asks for that tab. `--behind` opens tabs of the agent's own behind the window. [What the user sees, allows and can end](../README.md#share-a-tab-with-your-agent).

### The tab in front

Ask with `hemo --window snapshot`, over MCP `look {"what": "snapshot", "window": "front"}`. Once the user agrees you stay with that tab even if they switch tabs. Keep `--window` or `"window": "front"` on each call.

`No regular window of Hemoglobin is open without a profile`? A private window doesn't count. Open a page in Hemoglobin on the same computer, as the same user. A blank tab has no website to share. On Linux the agent and the window need the same `XDG_RUNTIME_DIR` if set.

### Behind the window

Start with `hemo --behind open localhost:3000`. Over MCP put `"window": "behind"` on each call.

- Each `--session NAME` has its own tabs, cookies and storage until `hemo --behind --session NAME quit`, 30 minutes without a command, or the end of `hemo mcp`. Tabs still in a window then belong to the user.
- While the user has such a tab in front of them, actions wait for a second of quiet, and `close`, `move`, `zoom` and `resize` are theirs. What they typed into a field or an editor is told as `(filled in by the user)`, with all else that is in it, until you `fill` it, and `network` leaves out what the page sent meanwhile; a script of yours could still read it in the page.
- `show "Please sign in here"` asks them to do something and waits up to 45 s for "Give it back". A number after the text sets the wait in milliseconds (under 1,000 means seconds), at most 10 minutes. Repeat the same words to wait on without telling them twice. In your own browser, `show` alone opens a window until they close it or you run `hide`. This doesn't work with `--once`.
- `hemo --behind --session NAME open https://mail.example --as-user` asks for a tab there with their own sign-in, and nothing loads before they agree. The question stands for 45 s, and longer if you try again. The yes counts for that tab, that website and you, until the tab closes. If it goes elsewhere, whoever led it there, you hear only which website that is, and `open` asks before it does so. `cookies`, `login` and `network slow` don't work there, links open no tabs, and files of other websites aren't kept. Over MCP it needs no NAME.
- Commands see ads and trackers, but not in the tab of a user who wants none, nor where you work as them. `hemo --window network` says what was blocked there.

## Proxies

In a sandbox whose only way out is a proxy, `HTTPS_PROXY`, `HTTP_PROXY`, `ALL_PROXY` and `NO_PROXY` count, and `SSL_CERT_FILE` for the certificate of a proxy that reads along. If the environment names no proxy, the settings of Windows, macOS, GNOME or Plasma count.

## Playwright, Puppeteer, Selenium and WebdriverIO

Playwright, from version 1.57 on, and Puppeteer start `hemo` over [WebDriver BiDi](https://w3c.github.io/webdriver-bidi/). Both need a path, not just a command on `PATH`. Use `./hemo` from its folder or give the full path:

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
- `launchPersistentContext()` of Playwright and `userDataDir` of Puppeteer keep cookies and storage in their folder, so a suite signs in once. Other contexts keep nothing.
- After `puppeteer.disconnect()` the browser stays as it is for `puppeteer.connect()`, with one connection at a time.
- `acceptInsecureCerts` and `ignoreHTTPSErrors` count for servers on this computer. From elsewhere pages with bad certificates never open.
- Passkeys and security keys are tried with [virtual authenticators](https://w3c.github.io/webauthn/#sctn-automation), as in Selenium's `add_virtual_authenticator()`.
- Only programs on this computer can connect, and no website can.
- Of BiDi, screencasts, extensions, `setBypassCSP` and the emulation of forced colours, scrollbars, text layout and the viewport tag are missing, and a new window is a new tab.
- Playwright and Puppeteer can't do everything over BiDi yet, whatever the browser. In Playwright touch, `postData()` of requests, `emulateMedia` for more than the colour scheme and transparent screenshots are missing, and `fill()` adds to what a number or email field has already: call `clear()` first. In Puppeteer `resourceType()`, `emulateMediaFeatures()`, `metrics()` and `accessibility` are missing.
