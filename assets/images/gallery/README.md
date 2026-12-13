# 📸 Your photos go here

Drop your own photos into this folder, then list them in
`assets/birthday/content.js` under `galleryImages`:

```js
galleryImages: [
  "../images/gallery/us1.jpg",
  "../images/gallery/us2.jpg",
  "../images/gallery/us3.jpg"   // any number of entries
],
```

- Any common image format works (`.jpg`, `.jpeg`, `.png`, `.webp`).
- The slider cycles through every file you list, in order, every 3 seconds.
- The three `placeholder-*.png` files are neutral placeholders — delete or
  replace them with your own photos.

No other file needs to change: the page reads `content.js`.
