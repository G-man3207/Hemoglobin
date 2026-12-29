# Next to Chrome

Two scripts that anybody can run. Their first lines say how.

- `browsers.mjs`: how long browsers take to start and to read a website, with how much memory, and how quick their scripts are. Each release is measured with it, in the summary of its workflow run.
- `answers.mjs`: how much an agent reads for a first look at a page and after a click, with `hemo mcp` and with Playwright MCP.

## Finding bugs

Agents test a small web app that they have never seen, some with `hemo mcp` and some with Playwright MCP and Chrome. Ten bugs are hidden in each app. Means of nine testers a side, three for each of three apps, on 26 December 2026:

| | `hemo mcp` | Playwright MCP |
|---|--:|--:|
| Hidden bugs found, of 10 | 9.8 | 9.9 |
| Other real bugs, all nine testers together | 11 | 9 |
| False reports | 0 | 0 |
| Minutes | 17.8 (11.6 to 22.9) | 27.8 (24.1 to 31.4) |
| Calls | 94 | 129 |
| Tokens written for the calls | 19,000 | 39,000 |
| Tokens read as text | 177,000 | 118,000 |
| Pictures looked at, and their tokens, about | 41 (52,000) | 22 (21,000) |

Both find the same. With `hemo` it takes about two thirds of the time, and the agent writes half as much but reads half as much again. Those with Playwright MCP mostly wrote scripts for it, which wait for fixed times, and for 30 seconds when something isn't there: 7 of the 10 minutes between them are time in which the tools worked.

- The apps are a library, a tool for invoices and a planner for meals: React, Vue, and pages without a framework, 1,600 to 1,800 lines each. Three agents wrote them and chose the bugs. Their brief named neither browser. [agent-bugs.tar.gz](https://github.com/G-man3207/Hemoglobin/releases/download/v0.1.1/agent-bugs.tar.gz) has the apps, the lists of their bugs, all briefs, and what connects a tester to a browser, to do the same again.
- Hemoglobin 7281a97a was built before a line of the apps was written and stayed as it was until the last report was in. Nobody who works on it looked at an app or the list of its bugs before that. Playwright MCP 0.0.88 with Chrome 159.0.8154.112 was the newest. Both had their default settings, but for `--headless` and `--no-sandbox`.
- All testers were Claude Opus 5.6 with the same brief and 40 minutes at most, and began at the same time for each app on the same machine. No run was left out. The time is from the first to the last call, with what the agent thinks in between.
- Other agents judged the reports without knowing who had used what, and tried each bug in Chrome that isn't in the key.
- One rule for the judges came late, after some reports: to do in Chrome what a person does, with the mouse and single keys. All three with `hemo` had found that the first choice in a list is lost in one app, and none with Playwright MCP. It is so in Chrome, but `selectOption` hides it, as it sends `input` and `change` from one script. Without this rule those three could have counted as false.
- The bugs were too easy to tell the two apart by what they find, and nine testers a side are few. Another model, or other apps, can give other numbers.
- After the test we read what the nine had been told: 54% of it were lines that the same agent knew already, word for word. Answers say less twice since then. The same calls, sent once more to the build right before that change (76d9f983) and to the one after it (0ab91bad), give 173,000 and 141,000 tokens, 19% less, and all 442 texts and amounts that the reports quote from the answers are still in them. That is a replay and no new test, so the table stays as it was.
- We had done the same before with five apps with which we had improved `hemo` all day. That says nothing about others, so it isn't here.

## What answers cost

On 28 December 2026 we ran `answers.mjs` with Hemoglobin 4fd53b322 and Playwright MCP 0.0.88 with Chrome 159.0.8154.112, without a window, on a rented server in Helsinki (Debian 13, 16 cores, Node 24.22.3). We counted the text the agent reads, in tokens (`o200k_base`, `gpt-tokenizer` 4.1.2). We counted the list of tools and their arguments separately, once.

| Tokens | `hemo mcp` | Playwright MCP | HTML | Words of the page: hemo | Playwright |
|---|--:|--:|--:|--:|--:|
| https://en.wikipedia.org/wiki/Coffee (1) | 10,442 | 141,600 | 472,774 | 33% | 100% |
| https://news.ycombinator.com/ | 4,801 | 12,535 | 10,987 | 100% | 100% |
| https://github.com/microsoft/playwright | 9,214 | 20,773 | 185,153 | 99% | 99% |
| https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/button (1) | 14,317 | 63,580 | 37,871 | 90% | 100% |
| https://www.bbc.com/news | 5,738 | 14,876 | 116,602 | 94% | 100% |
| https://www.theguardian.com/international (1) | 14,008 | 41,671 | 525,162 | 83% | 99% |
| https://www.gov.uk/ | 2,249 | 5,851 | 30,446 | 100% | 100% |
| https://www.python.org/ | 4,165 | 8,488 | 15,179 | 100% | 100% |
| https://react.dev/learn | 4,748 | 11,588 | 93,250 | 97% | 100% |
| https://pypi.org/project/requests/ | 3,868 | 8,666 | 100,607 | 100% | 100% |
| https://www.w3.org/ | 1,732 | 3,548 | 13,832 | 100% | 100% |
| https://www.nasa.gov/ | 2,670 | 7,187 | 137,153 | 95% | 100% |
| https://www.apple.com/ | 3,828 | 10,288 | 140,875 | 91% | 98% |
| https://arxiv.org/abs/1706.03762 | 2,682 | 5,325 | 14,763 | 100% | 100% |
| https://www.booking.com/ | 10,255 | 33,434 | 395,695 | 58% | 100% |
| https://www.openstreetmap.org/ | 686 | 1,901 | 14,970 | 100% | 100% |
| https://www.mozilla.org/en-US/ | 2,795 | 7,012 | 34,664 | 80% | 100% |
| https://www.who.int/ | 3,959 | 6,555 | 259,897 | 100% | 100% |
| https://docs.python.org/3/library/json.html | 9,907 | 26,009 | 34,926 | 95% | 100% |
| https://getbootstrap.com/ | 1,258 | 3,139 | 25,463 | 100% | 100% |
| **All 20 pages** | **113,322** | **434,026** | **2,660,269** | **91%** | **100%** |
| **Without those with (1), 17 pages** | **74,555** | **187,175** | **1,624,462** | **95%** | **100%** |
| Click button "Tools", https://en.wikipedia.org/wiki/Coffee (2) | 509 | 84 + 142,492 | | | |
| Click button "Code", https://github.com/microsoft/playwright | 156 | 720 | | | |
| Click button "Switch color theme", https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/button | 404 | 397 | | | |
| Click button "Show navigation menu", https://www.gov.uk/ (2) | 500 | 85 + 6,877 | | | |
| Click tab "Release history. Focus will be moved to the release history panel.", https://pypi.org/project/requests/ (2) | 2,468 | 111 + 32,123 | | | |
| Click button "Standards & groups", https://www.w3.org/ | 228 | 747 | | | |
| Click button "Explore", https://www.nasa.gov/ (2) | 535 | 126 + 8,281 | | | |
| Click tab "Code, Data, Media", https://arxiv.org/abs/1706.03762 (2) | 397 | 102 + 5,499 | | | |
| Click button "Health topics", https://www.who.int/ | 178 | 695 | | | |
| Click button "Toggle theme (auto)", https://getbootstrap.com/ | 43 | 313 | | | |
| **All 10 clicks** | **5,418** | **3,380 + 195,272** | | | |
| The tools, once | 1,094 | 4,722 | | | |

1. `hemo` stopped after 600 lines or 50,000 bytes and said so. These are the same three pages as on 26 December. The 17 in the README are the rest.
2. Playwright MCP did not include the changes in the answer to the click. The second number is the snapshot we asked for then.

- We kept the 20 pages chosen on 26 December. We had written down 36 before measuring anything and taken the first 20 that let both browsers in from this server. In that first test npm, IMDb and DuckDuckGo turned only Chrome away, IKEA turned both away, and Stack Overflow checked both for some seconds, which `hemo` didn't wait for.
- For a first look we sent `open` and `browser_navigate` together. `hemo` waits for the page to settle and answers with the page. Playwright MCP gives the name of a file. We counted that answer and a `browser_snapshot` three seconds after both answered. HTML is the page in Chrome then, not the file from the server. Websites change, so the numbers will too.
- We counted the different words in Chrome's visible text, and how many were in each answer. A word here is two or more letters or digits together, regardless of case. Each page counts equally. We round to whole percentages, so 100% can still miss a few words.
- Playwright MCP tells more of a long page. On Wikipedia's Coffee page, `hemo` stopped in the section on pests with 897 lines to go. It had 1,396 of Chrome's 4,293 words. On Booking.com it didn't reach the limit. The site showed different places: “Popular with travelers from Finland” here, “Explore United States” in Chrome. Only 401 of Chrome's 693 words were in both. The count measures that difference too.
- The first replies to ten clicks together cost less with Playwright MCP. For five clicks they named a file instead of showing the changes. On MDN even the answer with the new menu was shorter. If you want just one part of a page, `browser_find` in Playwright MCP and `snapshot` with a target in `hemo` can both give much shorter answers.

## A whole job in Vikunja

Sign in, create three tasks with due dates and labels, rename one, move one to another project, delete the third, check both lists, request an export and download the ZIP. Each agent had a private copy of Vikunja 2.9.1 with the projects and labels already there. Only the text of the browser was allowed, no scripts or pictures.

| Three runs, 28 December 2026 | `hemo mcp` | Playwright MCP |
|---|--:|--:|
| Jobs finished correctly | 3 of 3 | 3 of 3 |
| Calls | 21 | 76 |
| Commands in those calls | 43 | 76 |
| Tokens in the answers | 8,171 | 24,893 |

We ran three pairs of fresh agents, one pair at a time: Hemoglobin 0c23d4f0e and Playwright MCP 0.0.88 with Chrome for Testing 159.0.8154.112 and Node 22.24.0. For calls, commands and tokens we took the middle of three for each number. One `do` call can hold several commands. We counted the text of all replies from opening the page to the last call, not the list of tools or files the replies link to.

One more pair with Hemoglobin 4fd53b322, not in the table: 21 and 73 calls, 8,135 and 22,807 tokens. All eight finished. We checked the saved tasks and every ZIP: the two tasks kept their dates and labels, in the right projects. One job and a few agents say little about other jobs.
