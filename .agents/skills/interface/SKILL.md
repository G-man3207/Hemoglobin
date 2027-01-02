---
name: interface
description: How the window of Hemoglobin looks, moves and answers, and how to change it without making it slower, louder or harder to use. Use it for anything in `ui/` that a person sees: tabs, the address bar, menus, sheets, questions, notices, Settings, plugins, icons, colours, movement.
---

# The interface

Calm, quick and exact. Somebody who has used a Mac every day for years should feel at home at once, and somebody who wants nothing but a website should not notice the browser at all. The page is what people came for. We draw as little as we can around it, and each thing that we do draw is exactly where the eye and the hand expect it.

Take what exists before you make something new. A page of Settings that has the same row twenty times looks better than one with five fine kinds of rows.

## Before you change anything

1. Look at it as it is: with your own build, light and dark, with the tabs above and at the side. Read the code second.
2. Say in one sentence what a person notices afterwards. If you can't, leave it.
3. Look for the same thing elsewhere in the window. It changes everywhere or not at all.

## One measure for all

`ui/interface.blood` begins with the variables. Use them, and add none that has a single user.

- **Type:** `--note` for a remark, `--words` for the text itself, `--lead` for what a sheet is about, `--title` for a title. Only the heading of a whole page is larger. They grow with the text of the desktop, so a box around words has a `min-height` and a padding, or a width in `em`, and never a fixed height.
- **Room:** 4 pixels and multiples of it, or 2 between things that belong together. A sheet has `--rim` around rows and `--pad` around words.
- **Corners:** `--corner-s` in a control, `--corner` for a control or a row, `--corner-l` for a sheet. What lies inside has the smaller one.
- **Height:** what lies over the page is one level above it, with `--lift`. There is no second level.
- **Colours:** by what they mean, `--ink`, `--soft`, `--raised`, `--field`, and never by their value. Each has a light and a dark form, a colour of each space, and one for a contrast theme.

## What things mean

- **This one:** the one in front, or that Enter takes, has a short line of `--ink`: `--this` at the left in a list, `--this-word` below the word in a row of choices, and above the icon in the strip of tabs. Its ground alone is too close to that of the others. Nothing else has such a line.
- **Black** (`.choice.main`) is for the one button that does what the sheet is for, and for a switch that is on. With two black things in sight nobody knows which one counts.
- **Red** is ours: the brand, what asks for attention, and what goes wrong. It decorates nothing.
- **Off** is only an edge. **On** is full.
- **Two that look alike** differ by a letter or a word, such as the spaces at the side, and never by their colour alone.
- A **link** in a sentence is better than one more button below it.
- **A name that does something** says so: it is underlined while the mouse or the keyboard is on it, and its `title` is what comes ("Open"). In a menu, where each row does something, neither is needed.

## Where things come from

- What a button opens hangs from that button: `open_sheet(id, button)`, then `hang(box, button)`. It begins or ends where the button does, 4 pixels below.
- What a website asks hangs from its address (`tie`). A page can draw a box that looks like ours, but none that begins in our bar.
- What was just added shows where it is (`ring_at`). A notice below the page (`notify`) says it as well, and has the next step as a button: Undo, Open, Show in folder.
- What is hidden until the mouse comes, such as the cross of a tab, gives its place to the name until then. An empty tab, a question or a menu that was only the way to something goes once that is there.
- Whoever opens a list needs no notice that says the same. A notice never covers a row that somebody could want.
- A list that hides some of its rows shows that there are more: a row that is cut, a bar, or the button that finds one of them. What can only be done by a key has a place in sight as soon as somebody needs it.
- A notice is gone after some seconds. Steps that somebody has to take in another program stand in the place that they come back to.
- The right button opens a menu of ours for what is below it (`open_menu`). Whatever in the bar has none gets that of the bar (`bar_menu`), and the one that the desktop has for windows is an entry in there.
- Escape goes back by one step, and the keyboard returns to where it was.

## Movement

Movement tells where something went or came from. If it tells nothing, leave it out.

- `--quick` with `--comes` for nearly all of it, `--calm` for longer ways. No bounce.
- **It never costs the first picture.** What somebody asked for is there, usable, in the first picture after the key, and moves to its place from then on. Nothing waits for the end of an animation.
- Move with `translate`, `transform` and `opacity`. Rows go by `mark_rows()` before the change and `glide()` after it. A variable that an animation reads is registered with `inherits: false`, or each row hands it down to all that is in it.
- Only what is in sight moves. With 80 tabs that is what decides.
- Whoever clicks something that is on its way means the place where it goes: `under(e)`.
- **Nothing flashes.** What is over within 0.2 seconds shows no ring, no bar and no empty place. An icon or a name that is known already is there in the first picture.
- **What changes its state stays the same element.** Exchange its words and its picture. Made anew it loses the keyboard, the mouse over it and the sheet that hangs from it: `hemo.on('panels')`.
- With "reduce motion" nothing moves, `::before` and `::after` included. What only waits may still wait.

## For everybody

- Every action goes with the keys alone, in an order that fits what one sees, and the ring shows where the keyboard is. Whoever clicked needs no ring.
- A menu begins on its first entry when somebody pressed its button by the keys, and on none after a click or the right button. After an entry that leaves its tab where it is, or puts it into another list, whoever came by the keys is at that tab again: `'tab'` in the last place of that entry.
- What a picture or a colour says, a screen reader says in words: `aria-label`, `aria-expanded`, `aria-current`, `role="status"`. Only once, and nothing at all for what is decoration. A `title` is read behind the name: let it be word for word the same, say something more (its keys), or come only with the mouse, as on the tabs. A sheet that has the keyboard itself says what is in it with its name: Orca says a description twice there.
- Text has a contrast of 4.5 to 1 with its ground, and signs that mean something have 3 to 1. Compute it for light, dark and each colour of a space.
- Try it 320 pixels wide, in a low window, with text a third larger, and in a contrast theme.
- What scrolls under a sticky head needs `scroll-padding`, or the keyboard goes to places that nobody sees.

## Words

Short sentences as people talk. A button says what happens ("Open them here"), not "OK". A row says what it is, and a remark below what that means for whoever uses it. No word of ours for what other browsers have a word for: if there is one, `data-names` leads the search of Settings to it.

Words that come from a page, a plugin or a file are shown as text, short, with their source, and never as ours.

## Try it

- `blood test ui`. `interface_told` in `ui/ui_tests.blood` runs the interface with news from the browser, keys and clicks, and answers what it asked for, what went wrong and what a screen reader would hear. Replace `run('ui.ready')` in its text with a few lines more to measure anything: a size, a style, what has the keyboard.
- A new rule about places or states gets a test of that kind. See it fail before the mend.
- Then look at it in a window: `hemo --profile FOLDER`, light and dark, above and at the side, wide and narrow, by mouse and by keys. Films show what single pictures hide: take each picture after a key and look at the first three.
- Time from the key to the first picture, before and after, in turns, with 5, 16, 25 and 80 tabs. Opening, closing and switching tabs, the address and the menu don't become slower, not by a millisecond.
- Ask somebody to use it who has not seen it before, and don't explain anything. What they look for and don't find is the list for tomorrow.
