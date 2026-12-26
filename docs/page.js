const isCalm = matchMedia("(prefers-reduced-motion: reduce)").matches;
const hasMouse = matchMedia("(pointer: fine)").matches;
const all = (selector) => [...document.querySelectorAll(selector)];
gsap.registerPlugin(ScrollTrigger);

// ---------- smooth scrolling ----------

if (!isCalm) {
  const lenis = new Lenis({ lerp: .1, anchors: true });
  lenis.on("scroll", ScrollTrigger.update);
  gsap.ticker.add((seconds) => lenis.raf(seconds * 1000));
  gsap.ticker.lagSmoothing(0);
}

// ---------- the moon, travelling down the page ----------

const moonbox = document.getElementById("moonbox");
const drawMoon = makeMoon(document.getElementById("moon"));
const narrow = () => innerWidth < 832;
// Where the moon is in each part of the page, in shares of the window.
const STOPS = {
  "#top": () => ({ x: narrow() ? .84 : .74, y: narrow() ? .16 : .48, scale: narrow() ? .7 : 1, phase: .2, alpha: 1 }),
  "#sing": () => ({ x: .86, y: .2, scale: .45, phase: .55, alpha: .9 }),
  "#how": () => ({ x: .9, y: .14, scale: .32, phase: .75, alpha: .8 }),
  ".shot": () => ({ x: .08, y: .8, scale: .5, phase: .85, alpha: .7 }),
  "#motion": () => ({ x: .93, y: .14, scale: .28, phase: .92, alpha: .7 }),
  "#install": () => ({ x: .5, y: .5, scale: 1.45, phase: 1, alpha: .22 }),
};
const moon = { ...STOPS["#top"]() };
const names = Object.keys(STOPS);
names.slice(1).forEach((name, index) => {
  gsap.fromTo(moon, { ...STOPS[names[index]]() }, {
    ...STOPS[name](), ease: "none", immediateRender: false,
    scrollTrigger: { trigger: name, start: "top bottom", end: "top 20%", scrub: isCalm ? true : 1 },
  });
});

const pointer = { x: 0, y: 0 };
let drawn = "";
gsap.ticker.add((seconds) => {
  const x = moon.x * innerWidth + pointer.x * 14;
  const y = moon.y * innerHeight + pointer.y * 14 + (isCalm ? 0 : Math.sin(seconds) * 8);
  moonbox.style.transform = `translate(${x}px, ${y}px) scale(${moon.scale})`;
  moonbox.style.opacity = moon.alpha;
  const spin = isCalm ? 0 : seconds / 90 + pointer.x * .03;
  const next = `${moon.phase.toFixed(3)} ${spin.toFixed(3)}`;
  if (next !== drawn) drawMoon(moon.phase, spin), (drawn = next);
});

// ---------- stars ----------

const sky = document.getElementById("stars");
const skyContext = sky.getContext("2d");
let stars = [];
function makeStars() {
  sky.width = innerWidth;
  sky.height = innerHeight;
  stars = Array.from({ length: Math.round(innerWidth * innerHeight / 7000) }, () => ({
    x: Math.random() * innerWidth, y: Math.random() * innerHeight, size: Math.random() * 1.6 + .3, depth: Math.random(), beat: Math.random() * 6,
  }));
}
function drawStars(seconds) {
  skyContext.clearRect(0, 0, sky.width, sky.height);
  skyContext.fillStyle = "#fff";
  for (const star of stars) {
    const y = (star.y - scrollY * star.depth * .25) % sky.height;
    skyContext.globalAlpha = .25 + .6 * Math.abs(Math.sin(seconds * .7 + star.beat));
    skyContext.fillRect(star.x + pointer.x * star.depth * 18, (y + sky.height) % sky.height, star.size, star.size);
  }
}
makeStars();
addEventListener("resize", makeStars);
isCalm ? drawStars(1) : gsap.ticker.add(drawStars);

// ---------- arriving ----------

const loader = document.getElementById("loader");
if (isCalm) loader.remove();
else {
  gsap.timeline({ delay: .9 })
    .to(loader, { yPercent: -100, duration: .7, ease: "power4.inOut", onComplete: () => loader.remove() })
    .from("h1 .word", { yPercent: 70, opacity: 0, rotate: 6, stagger: .12, duration: .9, ease: "back.out(1.8)" }, "-=.25")
    .fromTo("h1 .marked", { "--mark": "0%" }, { "--mark": "100%", duration: .6, ease: "power3.inOut" }, "-=.4")
    .from(".hello, .lead, .actions", { y: 30, opacity: 0, stagger: .08 }, "-=.7")
    .from(".chip", { scale: 0, stagger: .09, ease: "back.out(2.5)" }, "-=.5")
    .from(".moonbox canvas", { scale: .3, rotate: -90, duration: 1.4, ease: "expo.out" }, "-=1.6");
}

// ---------- the pointer ----------

const tag = document.getElementById("tag");
const tagX = gsap.quickTo(tag, "x", { duration: .35, ease: "power3" });
const tagY = gsap.quickTo(tag, "y", { duration: .35, ease: "power3" });
const chips = all(".chip").map((chip) => ({
  depth: Number(chip.dataset.depth),
  x: gsap.quickTo(chip, "x", { duration: .8, ease: "power3" }),
  y: gsap.quickTo(chip, "y", { duration: .8, ease: "power3" }),
}));
if (hasMouse && !isCalm) {
  addEventListener("pointermove", (event) => {
    pointer.x = event.clientX / innerWidth - .5;
    pointer.y = event.clientY / innerHeight - .5;
    tag.style.opacity = 1;
    tagX(event.clientX + 14);
    tagY(event.clientY + 18);
    chips.forEach((chip) => (chip.x(pointer.x * chip.depth * 2), chip.y(pointer.y * chip.depth * 2)));
  });
  addEventListener("pointerover", (event) => {
    tag.textContent = event.target.closest(".chip, .flip, .wall button") ? "tap it" : "you";
  });
  all(".magnet").forEach((element) => {
    const x = gsap.quickTo(element, "x", { duration: .4, ease: "power3" });
    const y = gsap.quickTo(element, "y", { duration: .4, ease: "power3" });
    element.addEventListener("pointermove", (event) => {
      const box = element.getBoundingClientRect();
      x((event.clientX - box.left - box.width / 2) * .35);
      y((event.clientY - box.top - box.height / 2) * .35);
    });
    element.addEventListener("pointerleave", () => gsap.to(element, { x: 0, y: 0, duration: .7, ease: "elastic.out(1, .4)" }));
  });
}

// ---------- the toys ----------

all(".chip").forEach((chip) => chip.addEventListener("click", () => {
  const next = chip.dataset.flip;
  chip.dataset.flip = chip.textContent;
  chip.textContent = next;
  if (!isCalm) gsap.fromTo(chip, { scale: .6 }, { scale: 1, duration: .5, ease: "back.out(4)" });
}));

document.querySelector(".flip").addEventListener("click", (event) => event.currentTarget.classList.toggle("turned"));

all(".wall button").forEach((button) => button.addEventListener("click", () => {
  button.classList.toggle("saved");
  document.getElementById("count").textContent = all(".wall .saved").length;
}));

// ---------- what scrolling does ----------

const words = all(".karaoke span");
const sing = (share) => words.forEach((word, index) => word.classList.toggle("sung", index < share * words.length));
if (isCalm) sing(1);
else {
  ScrollTrigger.create({
    trigger: "#sing", start: "top top", end: "+=1400", pin: true,
    onUpdate: (self) => sing(self.progress * 1.1),
  });
  gsap.from(".tilt img", {
    rotateX: 42, scale: .8, ease: "none",
    scrollTrigger: { trigger: ".shot", start: "top bottom", end: "center center", scrub: 1 },
  });
  gsap.from(".note", {
    scale: 0, ease: "back.out(3)", stagger: .2,
    scrollTrigger: { trigger: ".shot", start: "center 60%", toggleActions: "play none none reverse" },
  });
}
document.querySelector(".ribbon p").textContent = document.querySelector(".ribbon p").textContent.repeat(4);
ScrollTrigger.refresh();

// ---------- the wave, as the app moves it ----------

// The app's own numbers: see lib/ui/shared/theme/app_motion.dart.
const STIFFNESS = 70;
const FRICTION = 2 * .92 * Math.sqrt(STIFFNESS);
const WAIT_SECONDS = .045;
const LINE_PIXELS = 58;

const rail = document.getElementById("rail");
const lines = [...rail.children].map((element) => ({ element, shift: 0, speed: 0, wait: 0 }));
let sung = 2;
let isWave = true;
let sinceChange = 0;
let isSeen = false;

function placeLines() {
  lines.forEach((line, index) => {
    line.element.style.transform = `translateY(${(index - sung + 1.5) * LINE_PIXELS + line.shift}px)`;
    line.element.classList.toggle("now", index === sung);
  });
}

function singLine(index) {
  const distance = (index - sung) * LINE_PIXELS;
  sung = index;
  sinceChange = 0;
  lines.forEach((line, at) => {
    if (isCalm) return;
    // The side it is moving toward goes first, so no line runs into another.
    const place = distance > 0 ? at - sung : sung - at;
    if (line.shift === 0) line.wait = isWave ? Math.min(Math.max(place + 2, 0), 7) * WAIT_SECONDS : 0;
    line.shift += distance;
  });
  placeLines();
}

function advance(seconds) {
  for (const line of lines) {
    for (let left = seconds; left > 0 && line.shift !== 0; left -= .004) {
      const step = Math.min(left, .004);
      if (line.wait > 0) { line.wait -= step; continue; }
      line.speed += (-STIFFNESS * line.shift - FRICTION * line.speed) * step;
      line.shift += line.speed * step;
    }
    if (Math.abs(line.shift) < .05 && Math.abs(line.speed) < 2) line.shift = line.speed = 0;
  }
  placeLines();
}

const nextLine = () => singLine(sung + 1 > lines.length - 3 ? 2 : sung + 1);
new IntersectionObserver(([entry]) => (isSeen = entry.isIntersecting)).observe(rail);
gsap.ticker.add((time, milliseconds) => {
  if (!isSeen) return;
  const seconds = Math.min(milliseconds / 1000, .05);
  advance(seconds);
  sinceChange += seconds;
  if (!isCalm && sinceChange > 2.2) nextLine();
});
document.getElementById("next").addEventListener("click", nextLine);
all(".switch [data-wave]").forEach((button) => button.addEventListener("click", () => {
  isWave = button.dataset.wave === "on";
  all(".switch [data-wave]").forEach((other) => other.setAttribute("aria-pressed", other === button));
  nextLine();
}));
placeLines();

// ---------- copying commands ----------

all(".copy").forEach((button) => button.addEventListener("click", async () => {
  const commands = button.parentElement.querySelector("code");
  try {
    await navigator.clipboard.writeText(commands.textContent);
    button.textContent = "Copied";
  } catch {
    getSelection().selectAllChildren(commands);
    button.textContent = "Selected, press Ctrl+C";
  }
  setTimeout(() => { button.textContent = "Copy commands"; }, 2500);
}));
