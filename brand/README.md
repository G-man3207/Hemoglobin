# The logo

<img src="logo.svg" alt="Hemoglobin" width="480">

Four drops, points together: hemoglobin has four parts, and each is the drop of [Blood](https://blood-lang.org). The box splits the name after `hemo`, which is the command.

## Files

| File | Use it for |
|---|---|
| `logo.svg` | The name with the mark. The first choice where there is room. |
| `mark.svg` | The mark alone, where the name is already nearby. |
| `icon.svg`, `icon.png` | App icons, avatars and favicons. The PNG is 512 × 512. |
| `card.png` | Link previews, 1280 × 640. |

`logo.svg` and `mark.svg` have no background. The letters in the box are holes, so what is behind shows through.

The pictures in the main README are in `docs/assets`.

## Colours

| | Hex | |
|---|---|---|
| Blood red | `#dc1f3a` | The logo, and what should stand out |
| Black | `#0e0e0e` | Backgrounds |
| White | `#f4f1ee` | Text on black |
| Grey | `#a39b97` | Quieter text on black |

## Type

The name is set in Anton with worn edges. Text in the pictures is OpenMono. Both are under the SIL Open Font License, and the files here contain only outlines, so nobody needs the fonts to see them.

## Do

- Put it on black, on white, or on a calm, plain colour far from red.
- Leave space around it, at least as wide as one drop of the mark.
- Keep `logo.svg` at least 120 pixels wide, and `mark.svg` at least 16. Below 120, use the mark.
- Where only one colour can be printed, make all of it black or all of it white.

## Don't

- Stretch, tilt or outline it, or add shadows and gradients.
- Move, remove or recolour single drops.
- Type the name in another font and call it the logo.
- Use the single drop for Hemoglobin. That one is Blood's.

## In the browser

The window has the mark on empty tabs, the logo on their page and in the settings, and the app icon for the desktop. All of them come from the files here; a test compares them.

Its colours are in `ui/interface.blood`: white and black from above, and warm greys between them. Red stays rare: the logo, the line that grows while a page loads, and the caret in the address bar. Focus is black or white, as a red frame would look like a mistake.

## In a README

```html
<img src="brand/logo.svg" alt="Hemoglobin" width="480">
```
