# 🖼️ Full-screen background of the final message scene

This folder holds the **photo behind the final message** — the picture of
you and Malak.

**Current background: `malak-and-moon.webp`** (both of you, portrait;
the same picture as `malak-and-moon.png` but ~17x smaller, which is why
the webp is the one wired in). It is connected in
`assets/birthday/content.js`:

```js
messageBackground: "../images/backgrounds/malak-and-moon.webp",
```

To swap it for another photo:

1. Drop the new file into this folder, e.g. `us.jpg`.
2. Open `assets/birthday/content.js` and point `messageBackground` at it:

```js
messageBackground: "../images/backgrounds/us.jpg",
```

Nothing else needs to change — `script.js` reads the path from there.

- `background-size: cover` fills the screen responsively, and the crop is
  anchored near the top (`background-position: center 6%`) so both faces
  stay in frame on wide screens without stretching.
- A subtle dark scrim sits between the photo and the Arabic text so the
  words stay readable while the photo keeps its original look.
- `placeholder-background.png` is the template's original neutral image;
  it is no longer used.
