<h1><img src="docs/assets/hero.svg" alt="Hemoglobin"></h1>

**A browser that you can share with your agent**, written from scratch in [Blood](https://blood-lang.org). The command is `hemo`.

<img src="docs/assets/joined.png" alt="A shopping cart in the Hemoglobin window whose total says NaN. The toolbar says that an agent clicks Pay now, and a red ring shows where. Beside it is what the agent reads: the page as text, that the user has selected NaN, the error in the console, and the answer of the server to the click.">

You are on a page, and something about it is wrong. Tell Claude Code or Codex to look at it. Usually the agent then starts a browser of its own, which isn't signed in and isn't where you are. Here it comes into the tab that you have open, once you said yes. It sees what you see and clicks along, while you watch and go on using the page.

Without a window the same program works for agents and scripts alone. It tests web apps, runs Playwright and Puppeteer suites, and reads websites. Pages come as short text, and each click or edit says what it changed.

Nothing in it comes from another browser. The HTML and CSS engines, layout, fonts, painting, JavaScript, WebAssembly, the software video decoders, the network code and the window are our own, in one program. On Linux for x86-64 it takes 43 MB and links only to glibc.

**It is young.** Many sites work, some don't, and nobody has audited its security. Don't do your banking in it yet.

## Install

    curl -fsSL https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.sh | sh

On Linux this installs the [newest release](https://github.com/G-man3207/Hemoglobin/releases/latest) in `~/.local`. Run it again to update. You need glibc 2.34 (2021) or later on arm64 or x86-64-v3 (AVX2 and BMI2).

If Hemoglobin is your default browser, choose another before you remove it. Delete `~/.local/bin/hemo` and `~/.local/share/applications/hemoglobin.desktop`. Under `~/.local/share` you can also remove `doc/hemoglobin`, `hemoglobin/Hemoglobin.py`, `metainfo/io.hemoglobin.hemo.metainfo.xml` and the icons named `hemoglobin.png` or `hemoglobin.svg` in `icons/hicolor/*/apps/`. Bookmarks, cookies, passwords and other data stay in `~/.local/share/hemo` and `~/.cache/hemo` until you delete those, too.

**AppImage on GNOME:** Right-click the file, choose Properties, scroll down and turn on Executable as Program. Then open it. In a terminal, `chmod +x` followed by the file name makes it executable. Without FUSE use `bin/hemo` from the archive instead.

On a Mac with a chip of Apple and macOS 15 or later the same line puts the app into `~/Applications`, and the command into `~/.local/bin`. With Homebrew it is `brew install --cask g-man3207/tap/hemoglobin`. The window is new there. VoiceOver reads it. For films Hemoglobin can use the chip to play H.264, VP9, HEVC and, on Macs that support it, AV1. HDR colours still look flat.

On Windows 10 and 11 it is one line in PowerShell, and again for an update:

    irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex

This puts Hemoglobin into the start menu and into `%LOCALAPPDATA%\Programs\Hemoglobin`, and `hemo` into your `Path`, without administrator rights. It is for x86-64 with AVX2, and for ARM, as in laptops with a Snapdragon. The window is new, too. Narrator and NVDA read it. "Installed apps" in the settings removes it again, but for what it kept for you: `%LOCALAPPDATA%\Hemoglobin`.

Then it opens like any other program, or in a terminal:

    hemo                            # opens a window
    hemo news.ycombinator.com       # opens a page in it

If the terminal doesn't know `hemo` yet, use the path the installer printed. On Windows, open a new terminal.

## Share a tab with your agent

At a terminal on this computer, run one of these lines once. From then on your agent starts `hemo mcp` itself:

    claude mcp add --scope user hemo -- hemo mcp    # Claude Code
    codex mcp add hemo -- hemo mcp                  # Codex CLI

In a new chat, `/mcp` shows whether `hemo` is there. [Other agents and editors, and what to do if it isn't](docs/agents.md#connect-your-agent).

Open a page in Hemoglobin and ask your agent: "Use hemo to look at my front tab. Why is the total wrong?" Your window asks whether the agent may come in. Once you allow it, both of you are on the same page, signed in as you are:

    = The user has selected "NaN" in e6 <span id="total">
    = The user has the mouse on button "Pay now" e5
    ! error: cart: the total is no number ['49.00', '129.00', '1,20'] (http://shop.localhost/cart:10:99)

- What you allow is this one tab, at this one website. If it goes elsewhere, whoever led it there, the agent only hears where that is, and you are asked again. Your other tabs, your cookies for other websites and the settings of your browser are out of its reach.
- The toolbar says what it does right now, a ring shows where it clicks and types, and `End` sends it away. So does closing the tab. Until then every program that runs as you could use your yes, as the window can't tell them apart.
- Let in only an agent that you trust. Its actions wait while you type or click in the page, and it leaves the keyboard in the address bar if you are there. Its network log omits what forms sent, but scripts can read fields on the page.
- At a terminal, `hemo --window snapshot` does the same, and so do most of the commands below.

### Or let it work behind your window

Say "Fill in that form behind my window, and show it to me when I have to sign." Then the agent has tabs of its own in your browser, which nobody sees, and you go on reading. A button in the toolbar lists them and says what it does there, or the side if you have your tabs at the side.

- `Show` brings one into your window as it is: the same page with all that stands in it, its history and its connections. `Put behind` sends it back, and the agent goes on there.
- Where only you can go on, the agent runs `show "Please sign in here"` and waits up to 45 seconds by default. Your window tells you once and leaves you the keyboard. Choose `Show`, then `Give it back`. The answer leaves out what you typed and what the page sent.
- Those tabs start with cookies and storage of their own, not your sign-ins. When the agent ends, its hidden tabs go away. A tab that you have in front of you stays yours.
- Where it needs your sign-in it asks for a tab as you, and your window says which agent wants to work at which website. Nothing loads before you allow it. Your yes is for that one tab at that one website, also when a page or a server leads it on, and the toolbar says "as you" for as long as there is such a tab. It never gets your saved passwords, and can't read out your cookies.
- At a terminal that is `hemo --behind open localhost:3000`, with tabs of its own for each `--session NAME`.
- You don't have to use Hemoglobin yourself for that. An agent in a browser of its own, without a window, opens one with `show`, and goes on without it once you close it.

## Next to Chrome

| | Hemoglobin | Chrome 158 |
|---|---:|---:|
| The program on the disk | 43 MB | 481 MB |
| Start, read a page, end | 60 ms | 357 ms |
| Memory with one page open | 44 MiB | 347 MiB |
| Read a website of 597 pages in 4 tabs | 10.5 s | 28.6 s |
| Most memory for that | 568 MiB | 1,750 MiB |
| Speedometer 3.1, more is better | 17.0 | 23.4 |

On 1 January 2027 Hemoglobin 0.10.0, 0.9.1 and Chrome ran without a window, driven by Puppeteer, one after the other on the same machine of GitHub, with an AMD EPYC 9V45. Each of them went first once, and each number is the middle of three runs. 0.10.0 was as fast as 0.9.1 there. Those machines differ, so compare the columns and not this table with an older one. `bench/browsers.mjs` makes one such run on yours. Chrome is ahead where scripts compute for long, since we have no JIT. On all 597 pages of the Python documentation the titles, numbers of links and lengths of the texts agreed.

| For agents | `hemo mcp` | Playwright MCP |
|---|---:|---:|
| A first look at 17 well-known pages | 75,000 tokens | 187,000 tokens |
| Share of the page's words in the answer, on average | 95% | 100% |
| The description of the tools, once | 1,100 tokens | 4,700 tokens |
| Sign in, edit tasks and download a ZIP in Vikunja | 8,200 tokens | 24,900 tokens |

On 28 December 2026 we counted what the agent read, not what it wrote. Playwright MCP gave more of a long page. We left three of the 20 pages out of this table because `hemo` stopped at its limit. In Vikunja we took the middle of three runs with a fresh agent each time.

We hid ten bugs in each of three web apps. On 26 December 2026, with three testers per app and tool, agents found 88 out of 90 with `hemo mcp` and 89 with Playwright MCP. With `hemo mcp` they took about two thirds of the time and read half as much text again.

[`bench/`](bench) has the scripts, the pages one by one, how we chose them, the job in Vikunja and the hunt for bugs.

## Browse

The keys here are for Linux and Windows. On a Mac the menu bar shows yours.

**Find a tab.** Press `Ctrl+Shift+A`. On a Mac use `Command+Shift+A` or choose "Find a Tab…" in the Window menu. Once there are many, a magnifying glass beside them does the same. Type part of a title or address. `Enter` takes you there, even in another window.

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/window-dark.png">
    <img src="docs/assets/window-light.png" alt="An empty tab in the Hemoglobin window on the next day: the logo, the address bar in the middle, and below it Reopen the last 6 tabs, with the names Salt marsh, Coastal walks, Along the harbour wall and 3 more. Then three sites that the user often goes to.">
</picture>

An empty tab lists your bookmarks and where you often go. If others see your screen, turn off "Show bookmarks and where I often go" in Settings. To bring those of Safari, Chrome, Firefox or others, choose "Bookmarks" in the menu, then "Import".

**Reopen your last tabs** from an empty tab. To do it every time, turn on "Open my last tabs when Hemoglobin starts" in Settings. That also keeps you signed in to sites that would sign you out when you quit.

Either way, your text, ticks and choices can come back in ordinary forms, not in rich text editors or embedded pages. What you wrote lies encrypted in your profile, with its key beside it, and goes when you clear the history. Passwords, one-time codes, card numbers and anything in private windows are never saved this way.

`Ctrl+,` opens Settings. Start typing to search them. No website can open or read Settings or the empty tab. Searches on the web go to DuckDuckGo unless you choose another engine. Suggestions are off at first: if you turn them on, the search engine hears what you type.

PDF files open like pages, with Save and Print at the top. You can jump to a page by number or use the table of contents if there is one. You see the sheets before you print. You can fill in, print and save ordinary PDF forms. Some forms made with Adobe LiveCycle need Acrobat Reader. Scripts in such a file never run, so sums are yours to work out.

With several tabs open, drag one out of the strip for a window of its own, or drop it in another window.

The disk cache for what websites sent has a budget of 256 MiB and goes with the history. A private window (`hemo --private`) forgets where you went. Files you download, bookmarks and some settings stay.

At startup and every four hours, a regular window asks GitHub for the address of the newest release, without cookies. Turn off "Say when there is a newer version" in Settings to stop this. An empty tab and the menu tell you of updates. Where offered, choose "Update", then "Restart" to go on with your tabs.

The button at the front of the address shows what a site keeps on your computer and offers "Delete site data and reload". A site has to ask to show notifications or see what you copied. You can take back your answer there or in Settings. A router or printer at home with a certificate of its own can be opened anyway, if you say so.

You can drop files and text from other programs on pages. On Linux the middle button pastes the last selection where enabled. Input methods for Chinese, Japanese and Korean work through IBus or Fcitx.

On Linux the window speaks both Wayland and X11. Under Wayland it follows the scale of each screen. `HEMO_X11=1` chooses X11. The tab strip is the title bar. Its buttons are where the desktop puts them, unless the desktop lays out the windows itself, as sway and i3 do.

When your computer runs short of memory, tabs that you haven't looked at for ten minutes can let go of theirs, the oldest first, and load again when you return. A tab stays awake if it plays something, downloads a file, can notify you, is pinned, has an agent in it or holds something you wrote. So does one where you are in a call. "Put to sleep" and "Put other tabs to sleep" in the menu of a tab do that at once, whether memory is short or not.

Where only a proxy leads out, `https_proxy`, `http_proxy`, `all_proxy` and `no_proxy` say which, as for curl: HTTP, HTTPS or SOCKS 5. `https_proxy` chooses the proxy for HTTPS sites. To encrypt the connection to the proxy itself, put `https://` in its address, as in `https_proxy=https://proxy.example:8443`. A name and port alone still mean HTTP. If the proxy's certificate doesn't check out, Hemoglobin stops there.

If the environment names no proxy, Hemoglobin follows the settings of Windows, macOS, GNOME or Plasma. On Linux the desktop portal can also choose a proxy by script. If such a script names several ways and the first proxy can't be reached, the next one leads on, and the first is asked again after five minutes. When an HTTP or HTTPS proxy asks you to sign in with a name and a password (Basic), the window names the proxy, says whether the connection to it is encrypted and remembers your answer only until you quit.

On Windows, servers and proxies of your company can hear from Windows who you are (Kerberos and NTLM), and nobody asks you: HTTP proxies that the settings of Windows name, and websites that Windows counts as local intranet. Those that count only by a rule, such as every name without a dot, also have to be in a private network, and this computer in that of your company. Others you add in the internet options, under "Security", "Local intranet", "Sites", and "Custom level", "Logon" there turns it off. Private windows and agents tell no website. Everywhere else the window asks you for a name and a password, and the password stays in this computer.

<a href="https://www.hemoglobin.io/#side"><img src="docs/assets/side.webp" alt="The Hemoglobin window with its tabs at the side: a favourite, a pinned tab and the tabs of today beside an article about salt marshes. At the bottom an agent that works at a tea shop asks: All filled in. Please check it, and pay. Below that are the buttons Not now and Show."></a>

If you like your tabs at the side, one below the other, `Ctrl+Shift+S` puts them there, and so do the menu and the settings. The page is a sheet beside them then and has the whole height of the window. The same keys put the side away: it comes back over the page while the mouse is at the left edge. Its edge can be pulled to make it wider. Below your tabs it lists the agents that work in this browser, each with what it does right now, and one that needs you says so there. "Above the page" in the settings leads back. In narrow windows the tabs stay above the page.

What you go back to every day can stay at the side. Drag a tab up there, or take "Pin" from its menu: favourites are icons in a row, and pinned tabs a list below them, with folders and with the names that you give them. `Ctrl+W` puts such a tab to rest. Its row stays, a click opens it again, and when it went elsewhere the arrow on the row leads back to its address. Below a thin line are the tabs of today, and "Clear" closes all of those; "Undo" brings them back. In your bookmarks, favourites are in "Favourites". Pinned tabs are in "Pinned" for the first space and in a folder named after each other space.

With the tabs above the page, "Pin" in the menu of a tab makes it an icon at the left end of the row, and "Unpin" a tab again. Once there is one, you can also drag tabs there and back. At the side these are your favourites.

Work, home and a journey can each have a space: a name, a colour, pinned tabs and tabs of today of its own. The `+` at the bottom of the side makes one, and a letter of its name stands there for each. Click that or push the side with two fingers. `Ctrl+Alt+Left` and `Ctrl+Alt+Right` take you from one space to the next. On GNOME use `Ctrl+Alt+PageUp` and `Ctrl+Alt+PageDown` instead. To go straight to a space, press `Ctrl+T`, type its name and choose it from the list. A tab goes to another space from its menu, or when you let go of it on that letter. A space can keep its sign-ins to itself: websites don't know you there from the others, so you can be in two accounts of the same website at once. You choose that when you make it. Favourites are in all spaces.

Two, three or four pages can stand side by side in one window, with the tabs at the side as well as above the page. Drag a tab to the left or the right edge of the page, take "Side by side with this page" from its menu, or "Open link side by side" from that of a link. "Open something side by side", in the menu of the tab that you are in, asks for an address. Their tabs are joined, and come and go together. The one that you click in has a frame and the keyboard, and the line between two of them can be pulled. "Alone again" in the menu of its tab takes one out. The tab of an agent can stand there as well: drag its row there, or take "Show beside this page" from its menu, and you read on while you see what it does.

<img src="docs/assets/beside.webp" alt="The Hemoglobin window with two pages side by side: at the left a Field notes article about tide pools, at the right the checkout of a tea shop, which an agent has filled in. At the bottom of the side it asks: All filled in. Please check it, and pay.">

With the tabs at the side `Ctrl+T` doesn't open an empty tab. It asks in the middle of the window where to go. As you type it finds open tabs, what is pinned, bookmarks and the history, and available commands by name: "Print", "Dark mode". `Ctrl+L` is the same for the address of the tab that you are in. `Enter` opens what is chosen, which is a search for your words at first: `↓` and then `Enter` takes what stands below. `Escape` leaves everything as it was.

Your spaces, favourites, pinned tabs and folders from Arc can come along. An empty tab can offer that where Arc has them, and so does "Import" in the list of bookmarks. On another computer choose "Import", then "From a file" if asked, and give it `StorableSidebar.json` from `~/Library/Application Support/Arc` on your Mac. A new space from a separate profile keeps its sign-ins to itself here, too, but you sign in anew.

In an ordinary window with tabs above the page, `Ctrl+Shift+B` shows or hides the bookmark bar below the address. With the tabs at the side the same keys show or hide one row, "Bookmarks", which opens it as a menu. Drag the button in front of an address onto the bar, or a link from a page. Folders open as menus, what doesn't fit is behind the `»` at the end, and the right button opens in a new tab, renames, deletes and makes folders. With "Import" in the list of bookmarks, or "From another browser" in the settings, the bar of your other browser comes along, with its folders. It is the folder "Bookmark bar" of your bookmarks. What wasn't on that bar comes with its folders into "Other bookmarks" at the end of ours.

The star or `Ctrl+D` bookmarks the page at once. Press it again to change the name, choose a folder or remove the bookmark. `Escape` leaves it as it was.

With `Tab` you reach this bar just after the menu button, even when it is empty. `Shift+F10` lets you make a folder or bookmark the page there. Move along the bar with the arrows and open a bookmark or folder with `Enter`. Rest the mouse on a folder marked `›` to open it beside the menu, or click or press `→` to open it at once. `←` takes you back one folder.

Drag a bookmark or folder between two rows, onto a folder or back to the bar. Hold it over a folder to open it, also with the tabs at the side. Or press `Shift+F10` on a row in the menu and choose "Move up", "Move down" or "Move to".

Click a folder with the middle button, or with `Ctrl` held down, to open its bookmarks in tabs behind this one. This leaves out the folders in it. For more than 15 tabs Hemoglobin asks first.

The window is dark or light as your system is, or as you choose in the settings, and so are websites that have both looks. With "Darken websites without a dark mode" all others get a dark one as well when the window is dark: light grounds turn dark and text light, blue stays blue, and photos, films and what a website draws itself stay as they are. The button at the front of the address says for a single website that it is always dark, or always light. Websites don't notice, and what you print and what agents see is the page as it was made.

A misspelled word gets a red line while you write, in your own languages and that of the page. The right button offers what you may have meant, and "Add to dictionary" makes it right. The dictionaries are those of your system. On Linux that is the package `hunspell-sv` for Swedish, and so on. The keys for play and pause, the button on your headphones and the media controls of your desktop work for what plays in a tab. Your desktop can show its picture and how far it is, and let you go to another place in it. A film you watch keeps the screen on, except for silent loops. "Film in the small window", in the menu of the right button, lets you watch while you do something else. A call can go there by itself when you change tabs. Games in a page hear your controller once you press a button on it. If links in other programs shall open here, the settings can see to that. While the browser is open, each can open in a small window: look at it and close it, or "Move to my tabs" keeps it.

A website can use your camera and your microphone, once you allow it for that website. As long as it does, its tab and the toolbar have a red sign. Click the sign in the toolbar and choose what to stop. On a Mac macOS asks about the camera and microphone separately, for all websites. A website can show others your screen or one of your windows, too: your system asks you which, and "Stop sharing" ends it. Calls go from browser to browser, or over a server as in Jitsi, LiveKit and apps built on mediasoup, with sound, pictures and messages. Others hear Opus and see VP8 or H.264 of you, and you see VP8, VP9 and H.264 of them. Without the camera or the microphone you still hear and see the others. In the same way a website learns where you are, once you allow it, for "Use my location" at a map or a shop, and has the sign while it follows you. Your system looks for your location if that is on in its settings. macOS and Windows 11 may ask for the browser as well. We write it down nowhere, and agents never hear it.

Hemoglobin leaves out what websites want from companies that show ads or follow people from one website to the next. Uncheck "Block ads and trackers" in the settings to turn that off. On 30 December 2026 we visited 53 news sites, shops and forums from the United States, with nothing clicked, and 26 showed their page without a question over all of it. With blocking on, the middle one of these asks for 148 files instead of 386, is quiet after 2.9 seconds instead of 8.7, and takes 173 MiB instead of 360. Many of the empty places that ads leave behind close, too. Some websites ask you to allow their ads again: "Allow ads and trackers on" with the name of the website, in the menu, does that for this one alone, and the settings list those that you allowed. The button at the front of the address says how many requests were left out. Which companies these are stands in [`adblock/quiet_names.blood`](adblock/quiet_names.blood), a list of our own from the requests we saw. Test suites and agents browsing on their own see it all.

When you sign in somewhere, it asks whether to save the password. From then on a click into the field offers it, at exactly that site; nothing fills itself in. Where you sign up, it offers a new password and keeps it. If another password manager does that for you, turn off "Offer to save passwords" in Settings; what is saved still fills in. Passwords lie encrypted on your disk, with their key in the keyring of your desktop. The menu lists them and takes in the files of other browsers, and no agent gets at them. Passkeys are kept the same way, behind a PIN that you make up for them, and on Linux security keys on USB work, too. Windows asks for either one itself. Names and addresses that you sent with a form are offered in the next one that asks for them, with all that it would get.

### Screen readers and keyboard

On Windows, Narrator and NVDA read pages, tell you which fields in a form are required and say what's wrong if you leave one empty. With Narrator, press `Narrator+Space` in a page once, and the arrow keys read it. When a website asks for your location, they read the question. On reaching it with `F6`, Narrator may say just "group". `Tab` reads out your choices. On a Mac, VoiceOver goes into a page when it opens and follows a link to a heading. It says what you type, delete and select in forms and editors, and names the buttons in the window as you go from one to the next with `Tab`.

On Linux, Orca reads the window and the page. In browse mode `H` finds the next heading, `K` the next link and `T` the next table. Move from cell to cell with `Alt+Shift` and the arrows. For these keys and to hear messages such as "Tickets sent" without leaving your place, save [Hemoglobin.py](packaging/Hemoglobin.py) and restart Orca:

- With Orca 48.1 and 49.1 the file goes in `~/.local/share/orca/orca-scripts/`.
- With Orca 50.1.2, `H` and `K` work without the file. To hear the messages and move between cells, put it in Orca's own `scripts` folder instead. On Ubuntu that's `/usr/lib/python3/dist-packages/orca/scripts/`.
- With Orca 51.2 the keys work without the file. To hear the messages, copy `share/hemoglobin/Hemoglobin.py` from the Linux archive into Orca's `scripts` folder, for example `/usr/lib/python3.15/site-packages/orca/scripts/` on Fedora 45.

On GNOME, turn on Zoom in Accessibility. The magnifier follows `Tab` from one place to the next and the caret as you type in a field or in the address bar. On GNOME 48 the on-screen keyboard can still cover a field the first time you tap it.

`F7` puts a caret in the page. Move it with the arrows, `Home`, `End`, `Page Up` and `Page Down`. Hold `Shift` as you go to select text. `Enter` opens the link at the caret. `F7` again turns it off. The first time it asks, and your profile remembers the choice. If Orca takes the arrows for reading, `Insert+A` puts it in focus mode.

`F6` takes you from the page to its address, on to the tabs if they are visible, and back. On a Mac hold `fn` as you press it. While a website waits for an answer, such as whether it may know where you are, or the browser asks to save a password, it leads to the question first. The page goes on meanwhile. Move between the tabs with the left and right arrows, or up and down at the side. `Enter` goes to one, `Shift+F10` opens its menu, and `Escape` goes back.

In Settings under Look, turn on “Home button” and choose an address for `Alt+Home` (`⇧⌘H` on a Mac), or leave it empty for a new tab.

`Ctrl+L` address, `Ctrl+T` new tab, `Ctrl+Shift+A` find a tab, `Ctrl+W` close, `Ctrl+Shift+T` reopen, `Ctrl+N` new window, `Ctrl+Shift+N` private window, `Ctrl+F` find on the page, `Ctrl+D` bookmark, `Ctrl+Shift+O` all bookmarks, `Ctrl+Shift+B` bookmark bar, `Ctrl` with `+` or `-` zoom, `Alt+Left` back, `F5` reload, `F11` full screen, `Ctrl+P` print, `Ctrl+S` save, `Ctrl+Alt+S` a picture of the page, `Ctrl+Shift+S` tabs at the side, `Ctrl+O` open a file, `Ctrl+H` history, `Ctrl+Shift+Delete` clear history and data, `Ctrl+,` settings.

To link straight to a sentence, select it, right-click and choose "Copy link to this text".

`Ctrl+J` opens Downloads. Choose a file with the up and down arrows. `Enter` opens a finished file or shows it in its folder. Right-click or press `Shift+F10` for "Copy its address" or "Remove from the list", which leaves the file on disk. Outside private windows, the last 100 finished downloads stay listed after you quit, without their web addresses.

`F12` opens developer tools beside the page or below it: its elements with the CSS rules behind each, a console, and its requests with what went out and came back. "Inspect" in the menu of the right button goes to one element, and `Ctrl+Shift+C` picks one. An agent in the same tab knows what you picked: "make this one wider" is enough.

Two fingers on a touchpad, or on a touch screen, bring a page as near as they go apart. It stays as it was laid out, and two fingers move over it. `Ctrl+0` goes back to your usual zoom. Under "Look" in the settings you can set it for all websites, from 50 to 200 percent. `Ctrl` with `+` or `-` changes it for one website. On a touch screen a finger scrolls and taps, one that stays opens the menu, and two quick taps zoom in on text or lead back. Pages find out that there is a touch screen and hear up to ten fingers at once.

## Test with it

Commands answer with what an agent, or a person at a terminal, wants to know next:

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
    ~ textbox "What needs doing?" e1 (focused)
    + checkbox "Buy bread" e3
    ~ 3 left (was 2)
    = sent: POST /api/todos 201

- Commands wait until the page is at rest, and answers tell what is new since the last one: `+` came, `-` went, `~` is different now, `=` is a word of the browser.
- `e1` always refers to the same thing. You can also [choose by name, text, CSS selector or a point in a screenshot](docs/agents.md#what-commands-act-on). A click tells you if something is disabled or covered.
- Lines with `!` say what went wrong meanwhile: errors in the console, failed requests, a page that scrolls sideways, crashes. `hemo audit` finds what the text can't show: things that are covered, cut off, hard to read, too small, broken or without a name. `hemo styles e5` says why something looks as it does: its box, and the CSS rules that apply to it with their files and lines.
- [Connect your agent](docs/agents.md#connect-your-agent) for the same answers over MCP, with or without a window.
- Selenium and WebdriverIO use `hemo driver`. Playwright (1.57 or newer) and Puppeteer start `hemo` themselves. [How to set up each one](docs/agents.md#playwright-puppeteer-selenium-and-webdriverio).

  We ran 121 tests from the suites of SvelteKit, Astro, Django, Vue and Turbo. With one line changed per suite to start the browser, and a newer Playwright for Turbo, all 121 passed.

[For agents and test suites](docs/agents.md) has the rest: phones, slow networks, other time zones, printing, and what is missing over BiDi.

## Plugins

[Write a plugin in ten minutes](docs/plugins.md): a style, a key, a command or a panel. Others add it by its address. First they see what `plugin.json` lets it do.

[Six to use and to learn from](plugin/examples): notes to write, search and copy, the text of Wikipedia as wide as the window, keys for the speed of a film, letters that click links, words explained by a language model you run on your own computer, and a list of whom pages asked besides their own website. If you have no plugins yet, look for "Try Notes" in Settings under Plugins.

A plugin with a panel gets a button beside the menu, or at the side if your tabs are there. If there isn't room, look in the menu itself. Open the panel in your own tab and the plugin learns the website's address unless you turned it off there. `Escape` closes the panel.

Right-click a button and choose "Hide the button". "Open Notes", for example, is then in the menu, and in the address bar when you type the plugin's name. To bring the button back, go to Settings, Plugins. Open the menu beside the plugin's name ("Change" or "Update…") and tick "Button in the window".

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/link-keys-dark.webp">
    <img src="docs/assets/link-keys-light.webp" alt="Link keys marks three coastal walks with the letters f, j and k. Pressing k opens The lighthouse.">
</picture>

**One that only you use** can do everything that you can. It is a folder in `~/.config/hemo/plugins`, on Windows in `%LOCALAPPDATA%\Hemoglobin\plugins`, whose `plugin.json` has no `"api"` and says which `pages` and `requests` it is about. There `page.js` runs in the pages themselves, and `main.js` has `hemo.run` for every command of the browser. `plugin/plugins.blood` has the details.

## How it is built

<img src="docs/assets/processes.svg" alt="Each page runs in a locked process, apart from pages of other websites. It asks the browser for the network, files and the window.">

- **Page processes.** A page runs in a process that can't open files, connect to anything or start programs: after it starts, the kernel refuses all of that. It only exchanges messages with the browser process, and `engine/page/protocol.blood` is all it can say. Frames and tabs opened by a page can share its process if they have the same origin. Workers run separately; those that share memory with their page are in its process, each with a thread of its own.
- **The browser process trusts no page.** Cookies, origins, CORS and storage are enforced there, by what it knows itself.
- **What others keep in a page stays there.** A chat or a film from another website has cookies and storage for this one website only, so nobody can follow you with them from one website to the next.
- **On a Mac the window is locked in, too.** It is in a process of its own, with much of the system's code around it. That process can't read your files or write any, reach the network, start programs or use the camera. Each camera and microphone that a website uses has a process of its own, which can do nothing else and ends with that, so the light is out then.
- **Films on the graphics card** have a process of their own, one for each page. It gets the films of that page and nothing else of yours. If it breaks or stops answering, the page plays on by itself. That is so on Macs, and on Windows where the card can do it. On Windows "Use the graphics card for films" in the settings turns it off, and on Linux "Use the graphics card for films and 3D" turns it on.
- **WebGL on the graphics card** of a Linux computer has a process of its own as well, one for each page, which can open no files and reach nothing else. It reads the shaders of the page and writes them anew, and checks every number before the driver hears of it. If it breaks or stops answering, the page goes on drawing by itself. It only starts once you turned that on in the settings.
- **The engine can't reach the system either.** The package `engine` has no capabilities, and the compiler checks that.
- **No JIT**, so no memory is ever both written by a page and run as code.
- For an `http:` link to a public website the window tries `https:` first. It goes back to `http:` if that fails, but never when the site asked for HTTPS only: the profile remembers that even after a restart.
- An address that you type without `http:` or `https:` opens over `https:`. If its server has none, as with some printers and routers, the page that says so has a button to open it without encryption. That holds only once: the next time it is tried with `https:` again.
- Some servers forget to send a certificate between their own and the root. Then the browser asks the address that their certificate names for it, as Chrome does: over plain HTTP and without cookies. What comes only counts if the whole chain holds with it.
- The interface of the window is itself a page, drawn by the engine.
- The usual user agent is that of Chrome with `Hemoglobin/` and its version in the first brackets: many sites turn away names they don't know, or send them old fonts. `navigator.vendor` and `productSub` are what the HTML standard asks of browsers with such a name.
- A website learns less about your computer than in Chrome 159, beside which we looked at all of it. WebGL gives it the same name for the graphics card on every computer, and draws the same there. Only what the card itself draws, on Linux once you turned that on, may tell by its pixels which kind it is. It doesn't hear how much memory you have, how fast your network is, where the window stands or whether there is a second screen. Only a page that can share memory between Workers hears how many processors you have, up to 16. As in Chrome it can find out the size of your screen, your time zone, your languages and which of its fonts you have.

## What it lacks

- Extensions of other browsers.
- WebGL on the graphics card of a Mac or a Windows computer: the page process draws it on the CPU.
- Films and WebGL on the graphics card by default on Linux. Try "Use the graphics card for films and 3D" in Settings. The switch appears only when your screen is on a card of NVIDIA, AMD or Intel. If Settings says 3D failed on the card, switch it off and on, then reload the page.
- Films and music with copy protection (DRM, Encrypted Media Extensions), as on Netflix. That is on purpose: what unlocks them is a closed program of another company, and everything in here is our own.
- Websites that open a folder of yours or write into your files (`showDirectoryPicker`, `showSaveFilePicker`). A page could do too much with that, so Firefox and Safari leave it out, too. You can choose files and folders for a page to read, and what it makes is a download.
- In calls: the sound of what you show, AV1, and pictures of you in anything but VP8 and H.264.
- `hyphens: auto` divides words of nineteen languages of Europe, but not of Czech, Slovak, Hungarian, Bulgarian or Latvian, and lines in Lao, Khmer and Burmese end between syllables, not always between words.
- A check for revoked certificates. Hemoglobin doesn't know if the issuer has withdrawn a website's certificate before it expires.
- An audit of its TLS by somebody outside the project: version 1.3 is Blood's own package. For servers that it can't talk to, the handshakes are `net/newer.blood`, and `net/older.blood` with version 1.2.
- HTTP/3; requests go over HTTP/2 and HTTP/1.1.

## Build

You need Git. On Linux you also need `curl` and Clang 16 or newer (18 or newer on ARM). On a Mac run `xcode-select --install` once and check that you have Apple Clang 17 or newer. Windows needs LLVM and the C++ desktop workload of Visual Studio Build Tools with a Windows SDK.

[Install Blood](https://github.com/anomalyco/blood/blob/v0.0.30/README.md#get-started) and put `blood` on your `PATH`. On [Windows](https://github.com/anomalyco/blood/blob/v0.0.30/docs/windows-bootstrap.md#install-it) use PowerShell and `-Version 0.0.30`. On Linux and Mac `workspace.blood` picks that version. Clone this repository and run these lines in the folder with that file:

    blood pkg fetch
    blood build hemo.main --lto thin -o ./hemo
    ./hemo --once open "data:text/html,Hello"

The last line prints `Hello` and exits. Run `./hemo` by itself for a window. On 31 December 2026 the build of 0.8.0 took about 13 minutes and 15 GiB of memory on GitHub's Ubuntu 24.04 with four processors.

`tools/pack.py` makes what others download. That also runs on older systems, and it is quicker: it brings its built-in scripts compiled, which each page of the build above does for itself, and it was built with a profile of what runs most. GitHub does that for tags matching `v*`, and `gh attestation verify FILE -R G-man3207/Hemoglobin` shows that a file comes from there. `AGENTS.md` has the map of the code and the rules for changing it.

A release for Linux can be built again, to the byte, so you can check that ours came from this source. In a container (`docker run -it -e HOME=/home/runner ubuntu:24.04`) with Blood 0.0.26 and Ubuntu's `curl git python3 clang-20 lld-20 libgcc-14-dev squashfs-tools`, these lines build version 0.10.4 and compare it with the list that we published:

    git clone -b v0.10.4 https://github.com/G-man3207/Hemoglobin && cd Hemoglobin && blood pkg fetch
    PATH=/usr/lib/llvm-20/bin:$PATH tools/pack.py out && cd out
    curl -fsSL https://github.com/G-man3207/Hemoglobin/releases/download/v0.10.4/SHA256SUMS | sha256sum -c --ignore-missing

They end with `OK` for the archive and the AppImage of your processor. The packages have to be those of the day of the release: once Ubuntu has newer ones, take an older image and `apt-get --snapshot`.

## License

Hemoglobin is free software under the [GNU General Public License, version 3](LICENSE).

Its data about characters and languages comes from Unicode, under the [Unicode License](UNICODE-LICENSE.txt), and the patterns that divide words from TeX and LibreOffice, under [licenses of their own](HYPHENS-LICENSE.txt).
