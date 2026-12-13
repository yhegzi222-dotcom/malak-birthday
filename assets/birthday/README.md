# 🎂 The Premium Birthday Website (second part)

This is the original template from
`github.com/gorairaju699-coder/Premium-Birthday-Website`, copied as-is
and hosted by `lib/birthday/birthday_screen.dart`. The Love Letter
experience (part 1) is untouched and comes first.

## Experience flow

1. Love Letter (part 1) → finish it (press YES, or close the letter).
2. A pink **Continue ➜** button fades in → fades into this page.
3. Click the gift box → surprise screen (confetti + music start).
4. **View Message ❤️** (was "View Memories") → full-screen message scene.
5. The message scene is the **final screen**: the Arabic message types
   itself out over the photo and the experience ends there — there is no
   "Continue" and nothing comes after it. The only control is
   **Back to First Page**, which returns to the Love Letter (it is still
   alive underneath — no reload, no restart).

> The template's gallery → video → letter → thanks → fireworks chain is
> still in `script.js` but has no caller left, so it can never appear.

## Where do I change things?

**Almost everything lives in one file: `content.js`**

| What | Key in `content.js` |
|---|---|
| Malak's name | `name` |
| Browser tab title | `pageTitle` |
| Hero / loader / typing texts | `heroTitle`, `heroSubtitle`, `typingText`, … |
| The "View Message" button | `viewMessageLabel` |
| **Your final message (Arabic, typed out)** | `finalMessage` — edit here only |
| Message scene heading | `messageHeading` |
| Message scene background | `messageBackground` → `malak-and-moon.png` |
| Gallery photos | `galleryImages` (array) — *unreachable, see note below* |
| Videos | `videoFiles` (array) — *unreachable, see note below* |
| Music | `musicFile` |
| Letter / thanks texts | `letterText`, `thanksText`, … — *unreachable, see note below* |

## Where do files go?

| Asset | Folder |
|---|---|
| Photos | `assets/images/gallery/` |
| Message-scene photo | `assets/images/backgrounds/` (now `malak-and-moon.png`) |
| TikTok videos (MP4) | `assets/videos/` |
| Music | `assets/audio/` |

Each folder has its own README with copy-paste instructions. After adding
files, edit `content.js` only — no other code file needs to change.

## Notes

- Every colour, gradient, texture and background effect is copied from
  the Love Letter's `love.css` (cream `#f7efe3`, gingham `#f3c6d2`,
  coral `#d97b73`, maroon `#7a2230`, paper/coral buttons, the same
  aurora + vignette + film-grain `.fx` atmosphere and grain texture), so
  both experiences share one seamless pink theme. Only colour values and
  the added `.fx` / back-button markup changed; layout, animations and
  interactions are the template's original ones.
- Confetti and the Poppins font load from CDNs (needs internet).
- The final scene is fully Arabic and right-to-left: `finalMessage` is
  typed out one character at a time by `script.js` (`startMessageTypewriter`)
  with a blinking caret that fades once the message is complete. The
  Amiri Arabic face also loads from Google Fonts.
- Original sources kept at `reference_projects/Premium-Birthday-Website`.
