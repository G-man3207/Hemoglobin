# Security

Hemoglobin is young, and nobody has audited its security. Reports are very welcome.

**[Report a problem privately](https://github.com/G-man3207/Hemoglobin/security/advisories/new).** Please don't write about it in an issue or a pull request, and keep it to yourself until there is a fix.

Say which version you have, what an attacker gets out of it, and give us something to try: a page, a file or a server that shows it, as small as you can make it. Findings of a scanner or an agent that nobody tried are closed.

## What counts

Whatever a website must not be able to do, such as:

- run code, read files or open connections outside the sealed process of its page,
- make the browser process believe something false: a page can only say what is in `engine/page/protocol.blood`,
- read cookies, storage or answers of another site,
- pass for another site, or get past the check of certificates,
- reach the command line, MCP or the driver.

A page that only crashes or hangs its own process is an ordinary bug, for an [issue](https://github.com/G-man3207/Hemoglobin/issues/new/choose).

## What to expect

One person answers, so give it some days. Fixes go into the newest `main` only. There is no bounty.
