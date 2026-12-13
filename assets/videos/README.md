# 🎬 Your TikTok videos (MP4) go here

Drop your TikTok videos into this folder as `.mp4` files, then list them
in `assets/birthday/content.js` under `videoFiles`:

```js
videoFiles: [
  "../videos/tiktok1.mp4",
  "../videos/tiktok2.mp4"
],
```

- Every entry becomes its own player in the video section, in order.
- `Birthday.mp4` is the template's original sample video, kept so the
  section works out of the box — replace it with yours.
