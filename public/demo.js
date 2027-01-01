const samples = [
  ["wander", "/ˈwɒn.dər/ · verb", "We like to ", " through the hills before sunset.", "To walk around without a particular destination."],
  ["summit", "/ˈsʌm.ɪt/ · noun", "From the ", ", we could see the entire valley.", "The highest point of a mountain."],
  ["trail", "/treɪl/ · noun", "A narrow ", " winds through the pine trees.", "A path through the countryside, often used for walking."],
];

const card = document.querySelector(".card");
const example = card.querySelector(".example");
const meaning = card.querySelector(".meaning");
const reveal = card.querySelector("button");
const controls = document.querySelector(".controls");
let index = 0;

function showAnswer(visible) {
  meaning.hidden = !visible;
  example.hidden = visible;
  reveal.textContent = visible ? "Show example" : "Show answer";
}

function move(step) {
  index = (index + step + samples.length) % samples.length;
  const [word, sound, before, after, definition] = samples[index];
  card.querySelector("h2").textContent = word;
  card.querySelector(".phonetic").textContent = sound;
  const term = document.createElement("strong");
  term.textContent = word;
  example.replaceChildren("“" + before, term, after + "”");
  meaning.textContent = definition;
  controls.querySelector("span").textContent = (index + 1) + " / " + samples.length;
  showAnswer(false);
  if (!matchMedia("(prefers-reduced-motion: reduce)").matches) {
    card.animate([{ transform: `translateX(${step * 14}px) rotate(${step * 2}deg)` }, { transform: "none" }], 260);
  }
}

showAnswer(false);
reveal.hidden = controls.hidden = false;
reveal.onclick = () => showAnswer(meaning.hidden);
controls.firstElementChild.onclick = () => move(-1);
controls.lastElementChild.onclick = () => move(1);
