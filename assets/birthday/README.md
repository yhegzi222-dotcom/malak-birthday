# 🎂 The Premium Birthday Website (second part)

This is the original template from
`github.com/gorairaju699-coder/Premium-Birthday-Website`, copied as-is
and hosted by `lib/birthday/birthday_screen.dart`. The Love Letter
experience (part 1) is untouched and comes first.

## Experience flow

1. Love Letter (part 1) → finish it (press YES, or close the letter).
2. A pink **Continue ➜** button fades in → fades into this page.
3. Click the gift box → surprise screen (confetti + music start).
4. **View Memories ❤️** → the template's original memories gallery:
   a Prev / Next photo slider with the video player underneath.
5. **💌 Read My Special Letter** → the letter, then the thanks
   section, then the fireworks.
6. ~7 seconds after the fireworks the full-screen Arabic message scene
   opens **by itself**. It is the **final screen**: the message types
   itself out over the photo and the experience ends there — there is
   no "Continue" and nothing comes after it. The only control is
   **Back to First Page**, which returns to the Love Letter reset to
   its bow-and-arrow opening screen (the iframe is reloaded, so the
   whole experience can be replayed from the start).

This is the original template's chain — gift → surprise → gallery →
video → letter → thanks → fireworks → message scene — restored exactly
as the upstream project has it, with only the text and the last step
(the Arabic message scene) customized.

## Where do I change things?

**Almost everything lives in one file: `content.js`**

| What | Key in `content.js` |
|---|---|
| Malak's name | `name` |
| Browser tab title | `pageTitle` |
| Hero / loader / typing texts | `heroTitle`, `heroSubtitle`, `typingText`, … |
| The "View Memories" button | `viewMessageLabel` |
| **Your final message (Arabic, typed out)** | `finalMessage` — edit here only |
| Message scene heading | `messageHeading` |
| Message scene background | `messageBackground` → `malak-and-moon.webp` |
| Gallery photos | `galleryImages` (array) |
| Videos | `videoFiles` (array) |
| Music | `musicFile` |
| Letter / thanks texts | `letterText`, `thanksText`, … |

## Where do files go?

| Asset | Folder |
|---|---|
| Photos | `assets/images/gallery/` |
| Message-scene photo | `assets/images/backgrounds/` (currently `malak-and-moon.webp`) |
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
- Original sources kept at the upstream repos:
  `hasib41/love-letter` and
  `gorairaju699-coder/Premium-Birthday-Website`.
