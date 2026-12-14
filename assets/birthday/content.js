/* ============================================================================
   CENTRAL CONTENT FILE — edit this one file to personalise the whole
   second part of the experience (the Premium Birthday Website template).

   Everything visible is read from here by script.js on page load:
   names, titles, all visible text, gallery photos, videos, music,
   and the final birthday message.

   HOW TO ADD YOUR OWN MEDIA
   ------------------------
   Drop the files into the folders below, then point the matching entry
   here at the file. Paths are relative to assets/birthday/ (this folder).

     photos      ->  assets/images/gallery/      e.g. "../images/gallery/us1.jpg"
     background  ->  assets/images/backgrounds/  e.g. "../images/backgrounds/malak-ai.jpg"
     TikTok MP4  ->  assets/videos/              e.g. "../videos/tiktok1.mp4"
     music       ->  assets/audio/               e.g. "../audio/birthday.mp3"

   After adding files, you do NOT need to touch any other file —
   index.html, style.css and script.js read everything from here.
   (Flutter bundles files listed in pubspec.yaml; the five media folders
   are already registered, so just drop files in and rebuild.)
   ========================================================================== */

window.BIRTHDAY_CONTENT = {

  /* ---------------------------------------------------------------------
     IDENTITY & TITLES
     --------------------------------------------------------------------- */

  // Malak's name — used in the final message scene heading.
  name: "Malak",

  // Browser tab title.
  pageTitle: "Happy Birthday, Malak 🎂",

  // Loader shown while the page starts.
  loaderText: "🎂 Loading Surprise...",

  // Hero (gift) screen.
  heroTitle: "Happy Birthday 🎂",
  heroSubtitle: "✨ Celebrate Every Moment ✨",
  typingText: "You are the best friend ever ❤️",   // typewriter line
  heroWishing: "Wishing you happiness, success and countless beautiful memories.",
  giftHint: "Click the Gift to Open Your Surprise ❤️",

  /* ---------------------------------------------------------------------
     SURPRISE SCREEN (after the gift box is opened)
     --------------------------------------------------------------------- */

  surpriseTitle: "🎉 Surprise! 🎉",
  surpriseText: "Wishing you a birthday filled with happiness, success and beautiful memories.",

  // The button that originally said "View Memories ❤️".
  // Original template wording: the button opens the memories gallery.
  viewMessageLabel: "View Memories ❤️",

  /* ---------------------------------------------------------------------
     FINAL MESSAGE SCENE  (the LAST screen of the experience — script.js
     opens it once the original gallery -> video -> letter -> thanks ->
     fireworks chain has finished; there is deliberately no "Continue")
     --------------------------------------------------------------------- */

  // Heading of the full-screen scene (Arabic, RTL). "{name}" is replaced
  // with the `name` value above. Kept short so it never repeats the
  // first line of the message typed underneath it.
  messageHeading: "ملك 🤍",

  /* ---------------------------------------------------------------------
     >>> الرسالة النهائية — عدّليها من هنا فقط <<<
     ---------------------------------------------------------------------
     This is the ONE place the final message lives. script.js reads it
     and types it out character by character over the photo, so you never
     need to touch index.html, style.css or script.js.

     - Written entirely in Arabic.
     - Use \n for a line break.
     - The emoji and Arabic punctuation are typed along with the text.   */

  finalMessage: "كل سنة وإنتِ طيبة يا بطتييي ❤️\nربنا يخليي ليا ينورعيني وحياتي كلها وميحرمنيش منك ابدا ويارب الايام والسنين الجايه كلها اشوفك مبسوطه وكويسه ومحققه كل اللي فنفسك🥰🫂",

  // Full-screen background of the message scene — the real photo of you
  // and Malak: assets/images/backgrounds/malak-and-moon.webp
  // (WebP of the original malak-and-moon.png — same 1086x1448 picture,
  //  2.05 MB -> 0.12 MB, which matters a lot on mobile data)
  messageBackground: "../images/backgrounds/malak-and-moon.webp",

  /* ---------------------------------------------------------------------
     GALLERY — your photos (the slider cycles through ALL of them)
     --------------------------------------------------------------------- */

  galleryTitle: "📸 Beautiful Memories",
  gallerySubtitle: "Every picture holds a beautiful story ❤️",

  // Add/remove entries freely — any number of photos is supported.
  // PLACEHOLDER images ship with the app; replace them with your own.
  galleryImages: [
    "../images/gallery/placeholder-1.png",
    "../images/gallery/placeholder-2.png",
    "../images/gallery/placeholder-3.png"
  ],

  /* ---------------------------------------------------------------------
     VIDEOS — your TikTok videos as local MP4 files
     --------------------------------------------------------------------- */

  videoTitle: "🐶 Funny Memory 🐶",

  // Add/remove entries freely — every entry becomes a video player.
  // PLACEHOLDER: the template's original Birthday.mp4 is kept so the
  // section works out of the box; replace it with your TikTok videos.
  videoFiles: [
    "../videos/Birthday.mp4"
  ],

  /* ---------------------------------------------------------------------
     LETTER & THANKS (original template texts — kept verbatim)
     --------------------------------------------------------------------- */

  letterTitle: "💖 A Letter For You 💖",
  letterText: "Thank you for always being there. Every memory with you is priceless.\nMay your life be filled with happiness, success, and endless smiles.\nHappy Birthday! ❤️🎂",

  thanksTitle: "❤️ Thank You ❤️",
  thanksText: "Thank you for every laugh,\nevery memory,\nand every moment we shared.\n\nMay all your dreams come true. ❤️\n\nHappy Birthday 🎂✨",
  thanksHeading: "Happy Birthday 🎂",
  backToTopLabel: "⬆ Back to Top",

  /* ---------------------------------------------------------------------
     MUSIC
     --------------------------------------------------------------------- */

  // Starts when the gift box is clicked (as in the original template).
  musicFile: "../audio/birthday.mp3"

};
