console.log("NEW SCRIPT LOADED");

/* ---- central content (content.js > window.BIRTHDAY_CONTENT) ------------ */
const C = window.BIRTHDAY_CONTENT || {};

function applyText(el, value) {
    if (!el || value === undefined || value === null) return;
    el.innerHTML = String(value).replace(/\n/g, "<br>");
}

function applyContent() {
    if (C.pageTitle) document.title = C.pageTitle;

    applyText(document.getElementById("loaderText"), C.loaderText);
    applyText(document.getElementById("heroTitle"), C.heroTitle);
    applyText(document.getElementById("heroSubtitle"), C.heroSubtitle);
    applyText(document.getElementById("heroWishing"), C.heroWishing);
    applyText(document.getElementById("giftHint"), C.giftHint);

    applyText(document.getElementById("surpriseTitle"), C.surpriseTitle);
    applyText(document.getElementById("surpriseText"), C.surpriseText);
    applyText(document.getElementById("viewMessageBtn"), C.viewMessageLabel);

    applyText(document.getElementById("galleryTitle"), C.galleryTitle);
    applyText(document.getElementById("gallerySubtitle"), C.gallerySubtitle);

    applyText(document.getElementById("videoTitle"), C.videoTitle);
    applyText(document.getElementById("letterTitle"), C.letterTitle);
    applyText(document.getElementById("letterText"), C.letterText);

    applyText(document.getElementById("thanksTitle"), C.thanksTitle);
    applyText(document.getElementById("thanksText"), C.thanksText);
    applyText(document.getElementById("thanksHeading"), C.thanksHeading);
    applyText(document.getElementById("backToTopBtn"), C.backToTopLabel);

    // Music file from the central config. Only the path is set here —
    // preload="none" means no download happens until showSurprise()
    // calls music.load() on the gift click.
    const music = document.getElementById("music");
    const musicSource = music ? music.querySelector("source") : null;
    if (musicSource && C.musicFile) {
        musicSource.src = C.musicFile;
    }

    // First gallery image from the central config.
    const slider = document.getElementById("slider");
    if (slider && photos.length) {
        slider.src = photos[0];
    }

    // One video player per entry in videoFiles.
    renderVideos();
}
/* ------------------------------------------------------------------------ */

function showSurprise() {

    const gift = document.getElementById("giftBox");

if(gift){
    gift.style.transition = "0.5s";
    gift.style.transform = "scale(0) rotate(360deg)";
}

    document.getElementById("hero").style.display = "none";

    document.getElementById("surprise").style.display = "block";

    document.getElementById("surprise").scrollIntoView({
        behavior: "smooth"
    });

    if (typeof confetti === "function") {
        confetti({
            particleCount: 200,
            spread: 120,
            origin: { y: 0.6 }
        });
    }

    const music = document.getElementById("music");

    // Start the music here, on the click (the design's intent) — the
    // track was not downloaded when the page opened (preload="none").
    if (music) {
        music.load();
        music.currentTime = 0.3;

        music.play()
        .then(() => {
            console.log("Music started");
        })
        .catch((err) => {
            console.log(err);
        });
    }
}

/* ---- decorative-motion gate ------------------------------------------
   The hearts, balloons, sparkles and background confetti must look and
   behave exactly the same on screen, but they must not do any work while
   nobody can see them:
     - the full-screen message scene covers this page (z-index 1000000),
     - the tab/iframe is in the background,
     - the visitor asked the OS for reduced motion.
   User-triggered one-shot bursts (the gift confetti, the firework show)
   are deliberately not gated: they are momentary rewards, not loops. */
const decorativeMotionOK =
    !window.matchMedia("(prefers-reduced-motion: reduce)").matches;

function decorativeVisible() {
    return decorativeMotionOK &&
        !document.hidden &&
        !document.documentElement.classList.contains("scene-open");
}

let sliderInterval;

function showGallery() {

    document.getElementById("surprise").style.display = "none";
    document.getElementById("gallery").style.display = "block";
    document.getElementById("videoSection").style.display = "block";

    // The section is on screen now, so (and only now) the video files
    // from content.js may be attached — up to 19 MB stays off the
    // network until this moment.
    attachVideoSources();

    document.getElementById("gallery").scrollIntoView({
        behavior: "smooth"
    });

    if (!sliderInterval) {
        sliderInterval = setInterval(nextPhoto, 3000);
    }
}

/* ---- full-screen message scene (LAST screen: opened by this file 7s
        after the original chain finishes, see fireworkShow below) -------- */
function openMessageScene() {

    const scene = document.getElementById("messageScene");
    if (!scene) return;

    // All content comes from content.js.
    const heading = C.messageHeading || ("Happy Birthday, " + (C.name || ""));
    applyText(document.getElementById("messageHeading"),
        heading.replace(/\{name\}/g, C.name || ""));

    const bg = document.getElementById("messageBg");
    if (bg) {
        bg.style.backgroundImage = C.messageBackground
            ? 'url("' + C.messageBackground + '")'
            : "none";
    }

    scene.style.display = "block";
    scene.setAttribute("aria-hidden", "false");

    // Restart the entrance animations.
    scene.classList.remove("is-open");
    void scene.offsetWidth;
    scene.classList.add("is-open");
    // Everything on this page now sits behind the opaque scene: CSS
    // pauses it (style.css html.scene-open) and the spawn loops skip it.
    document.documentElement.classList.add("scene-open");

    spawnSceneParticles(scene);
    document.body.style.overflow = "hidden";

    // The Arabic message is typed out here, one character at a time.
    // It has to run after the scene is displayed so the finished height
    // can be measured and the layout reserved.
    startMessageTypewriter();
}

/* ---- Arabic typewriter for the final message -------------------------
   Reveals content.js > finalMessage one grapheme at a time with a
   blinking caret that rides along at the end of the line. Arabic is
   written right-to-left, so the caret travels leftwards and the text is
   anchored to the right edge (see .message-scene__body). */
let messageTypingTimer = null;
let messageFadeTimer = null;

function stopMessageTypewriter() {
    if (messageTypingTimer) {
        clearTimeout(messageTypingTimer);
        messageTypingTimer = null;
    }
    if (messageFadeTimer) {
        clearTimeout(messageFadeTimer);
        messageFadeTimer = null;
    }
}

/* Grapheme clusters, not code units: ❤️ is two code points and other
   emoji can be several — typing them by code unit would show a broken
   half-glyph for a beat. */
function segmentGraphemes(str) {
    if (typeof Intl !== "undefined" && typeof Intl.Segmenter === "function") {
        try {
            const seg = new Intl.Segmenter(undefined, { granularity: "grapheme" });
            return Array.from(seg.segment(str), s => s.segment);
        } catch (err) { /* fall through to the plain splitter */ }
    }
    return Array.from(str);
}

function messageDelayFor(ch) {
    // Natural rhythm: a little jitter on every character, then longer
    // beats after punctuation, line breaks, spaces and emoji.
    let delay = 38 + Math.random() * 44;          // 38 - 82 ms
    if ("،.؟!:؛\n".indexOf(ch) !== -1) delay += 175;
    else if (ch === " ") delay += 14;
    else if (/[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]/u.test(ch)) {
        delay += 145;
    }
    return delay;
}

function finishMessageTypewriter(caret) {
    messageTypingTimer = null;
    if (!caret) return;
    // Keep blinking for a few beats, then fade the caret away smoothly.
    messageFadeTimer = setTimeout(function () {
        caret.classList.add("is-done");
        messageFadeTimer = null;
    }, 1700);
}

function startMessageTypewriter() {
    const el = document.getElementById("messageBody");
    if (!el) return;

    stopMessageTypewriter();

    const full = (C.finalMessage !== undefined && C.finalMessage !== null)
        ? String(C.finalMessage)
        : "";

    // Reserve the finished height first, so the heading and both buttons
    // never creep around while the text is still growing.
    el.style.minHeight = "";
    el.textContent = full;
    const finalHeight = el.offsetHeight;
    if (finalHeight > 0) el.style.minHeight = finalHeight + "px";

    const chars = segmentGraphemes(full);

    // Start from an empty box, as if the page had not typed anything yet.
    let shown = "";
    el.textContent = "";

    const caret = document.createElement("span");
    caret.className = "msg-cursor";
    caret.setAttribute("aria-hidden", "true");
    el.appendChild(caret);

    // Amiri (the Arabic face) may still be loading, and its metrics are
    // not the fallback's — re-measure once it lands so the reserved box
    // matches the finished text exactly.
    if (document.fonts && document.fonts.ready) {
        document.fonts.ready.then(function () {
            // Only while this exact run is still on screen: a reopened
            // scene has a different caret, and this one is gone.
            if (!caret.isConnected) return;
            const prevMin = el.style.minHeight;
            el.style.minHeight = "";
            const partial = el.textContent;      // whatever is typed so far
            el.textContent = full;              // measure the finished box
            const h = el.offsetHeight;
            el.textContent = partial;
            el.appendChild(caret);              // textContent wiped it
            el.style.minHeight = (h > 0) ? h + "px" : prevMin;
        }).catch(function () { /* fonts.ready is best-effort only */ });
    }

    if (!chars.length) {
        finishMessageTypewriter(caret);
        return;
    }

    let typedCount = 0;
    const step = function () {
        if (typedCount >= chars.length) {
            finishMessageTypewriter(caret);
            return;
        }
        const ch = chars[typedCount++];
        // textContent (not innerHTML) keeps the raw "\n" line breaks —
        // white-space:pre-line turns them into lines — and never
        // re-parses the Arabic or the emoji as markup.
        shown += ch;
        el.textContent = shown;
        el.appendChild(caret);
        messageTypingTimer = setTimeout(step, messageDelayFor(ch));
    };

    // A short beat before the first letter so the empty page reads as
    // intentional rather than broken.
    messageTypingTimer = setTimeout(step, 420);
}

/* ---- the message scene is the END of the experience -------------------
   The original template chain is fully restored and reachable:
   gift -> surprise -> gallery (Prev/Next) -> video -> letter -> thanks ->
   fireworks. When that chain finishes, showLetter() opens this scene, so
   it stays the LAST screen. There is no "Continue" and no
   closeMessageScene(): once the Arabic message has finished typing the
   visitor stays here for as long as they want, and the only way out is
   "Back to First Page" below, which returns to the Love Letter. */

/* ---- "Back to First Page" (message scene) ----------------------------
   Sets a flag the Flutter host polls (the same mechanism used the other
   way round for the Love Letter's Continue button — see
   lib/birthday/back_watcher_*.dart). Flutter pops this route, which
   returns to the Love Letter screen that is still alive underneath:
   no reload, no restart, no extra navigation stack. */
function backToFirstPage() {
    window.__backToFirst = true;
    document.body.setAttribute("data-back-to-first", "true");
}

function spawnSceneParticles(scene) {
    const wrap = document.getElementById("messageParticles");
    if (!wrap) return;
    wrap.innerHTML = "";

    for (let i = 0; i < 16; i++) {
        const p = document.createElement("span");
        p.className = "message-particle";
        p.textContent = (i % 4 === 0) ? "❤️" : "✨";
        p.style.left = (Math.random() * 100) + "%";
        p.style.fontSize = (12 + Math.random() * 14) + "px";
        p.style.animationDuration = (6 + Math.random() * 8) + "s";
        p.style.animationDelay = (-Math.random() * 10) + "s";
        wrap.appendChild(p);
    }
}
/* ------------------------------------------------------------------------ */

/* ---- video players rendered from content.js > videoFiles --------------
   The players are created with the page, but their files are attached
   only when the section is actually revealed (showGallery). With
   preload="none" nothing is downloaded before then — the section is
   hidden in the current flow, so the 19 MB file normally never loads. */
function renderVideos() {

    const wrap = document.getElementById("videoList");
    if (!wrap) return;

    const files = (Array.isArray(C.videoFiles) && C.videoFiles.length)
        ? C.videoFiles
        : [];

    wrap.innerHTML = "";

    files.forEach(function (src) {
        const video = document.createElement("video");
        video.controls = true;
        video.preload = "none";
        video.dataset.src = src;

        wrap.appendChild(video);
    });
}

function attachVideoSources() {
    const videos = document.querySelectorAll("#videoList video[data-src]");
    videos.forEach(function (video) {
        const source = document.createElement("source");
        source.src = video.dataset.src;
        source.type = "video/mp4";
        video.appendChild(source);
        delete video.dataset.src;
        video.load();
    });
}
/* ------------------------------------------------------------------------ */
const text = (C.typingText !== undefined && C.typingText !== null)
    ? C.typingText
    : "You are the best friend ever ❤️";
let i = 0;

function typeWriter() {
    if (i < text.length) {
        document.getElementById("typing").innerHTML += text.charAt(i);
        i++;
        setTimeout(typeWriter, 80);
    }
}

window.addEventListener("load", function () {
    typeWriter();
});

const photos = (Array.isArray(C.galleryImages) && C.galleryImages.length)
    ? C.galleryImages
    : [
    "../images/gallery/placeholder-1.png",
    "../images/gallery/placeholder-2.png",
    "../images/gallery/placeholder-3.png"
];
let current = 0;

function nextPhoto() {

    current++;

    if (current >= photos.length) {
        current = 0;
    }
    document.getElementById("slider").style.opacity = "0";
    
    setTimeout(() => {

        document.getElementById("slider").src = photos[current];
        document.getElementById("slider").style.opacity = "1";

    }, 300);

}

function prevPhoto() {

    current--;

    if (current < 0) {
        current = photos.length - 1;
    }

    document.getElementById("slider").style.opacity = "0";

    setTimeout(() => {

        document.getElementById("slider").src = photos[current];
        document.getElementById("slider").style.opacity = "1";

    }, 300);

}
function showLetter(){

    document.getElementById("letterSection").style.display = "block";

    document.getElementById("letterSection").scrollIntoView({
        behavior:"smooth"
    });

  setTimeout(function(){

    document.getElementById("thanksSection").style.display = "block";

    document.getElementById("thanksSection").scrollIntoView({
        behavior:"smooth"
    });

    setTimeout(() => {
        fireworkShow();

        /* The Arabic message scene is the LAST screen of the experience.
           The original template simply ends here (its "Back to Top" button
           stays exactly as it was), so the scene is opened automatically
           once the thank-you note and the firework show (8 bursts, 4 s)
           have had their moment. There is no "Continue" button — the only
           way out of the scene is "Back to First Page" (see
           backToFirstPage() below), which returns to the Love Letter. */
        setTimeout(openMessageScene, 7000);
    }, 800);

},1000);
}
setInterval(function(){

    // No new hearts while they cannot be seen (see decorativeVisible).
    if (!decorativeVisible()) return;

    const heart = document.createElement("div");

    heart.classList.add("heart");

    heart.innerHTML = "❤️";

   heart.style.left = Math.random() * window.innerWidth + "px";
   heart.style.fontSize = (20 + Math.random() * 20) + "px";

    heart.style.bottom = "-30px";

    document.body.appendChild(heart);

    setTimeout(function(){

        heart.remove();

    },5000);

},800);
if (typeof confetti === "function") {

    setInterval(() => {

        // The canvas sits behind the message scene and the hidden tab:
        // skip drawing what no one can see.
        if (!decorativeVisible()) return;

        confetti({
            particleCount: 5,
            spread: 60,
            origin: {
                x: Math.random(),
                y: 0
            }
        });

    }, 1000);

}
function fireworkShow() {

    if (typeof confetti !== "function") {
        console.log("Confetti library not loaded");
        return;
    }

    for (let i = 0; i < 8; i++) {

        setTimeout(() => {

            confetti({
                particleCount: 150,
                spread: 120,
                startVelocity: 50,
                origin: {
                    x: Math.random(),
                    y: Math.random() * 0.6
                }
            });

        }, i * 500);

    }

}
window.addEventListener("load", function () {

    setTimeout(function () {

        const loader = document.getElementById("loader");

        if (loader) {
            loader.style.opacity = "0";

            setTimeout(function () {
                loader.style.display = "none";
            }, 500);
        }

    }, 2000);

});
document.addEventListener("mousemove", function(e){

    // Sparkles are decorative: skip them when they would be invisible.
    if (!decorativeVisible()) return;

    const sparkle = document.createElement("div");

    sparkle.className = "sparkle";

    sparkle.style.left = e.pageX + "px";
    sparkle.style.top = e.pageY + "px";

    document.body.appendChild(sparkle);

    setTimeout(() => {
        sparkle.remove();
    }, 800);

});
setInterval(() => {

    // No new balloons while they cannot be seen (see decorativeVisible).
    if (!decorativeVisible()) return;

    const balloon = document.createElement("div");

    balloon.className = "balloon";

    balloon.innerHTML = "🎈";

    balloon.style.left = Math.random() * window.innerWidth + "px";

    balloon.style.fontSize = (40 + Math.random() * 30) + "px";

    document.body.appendChild(balloon);

    setTimeout(() => {
        balloon.remove();
    }, 10000);

}, 2500);

/* Apply everything from content.js once the DOM is ready (the script tag
   sits at the end of <body>, so the elements already exist). */
if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", applyContent);
} else {
    applyContent();
}
  
