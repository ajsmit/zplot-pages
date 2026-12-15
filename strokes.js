// Update both the displayed source and the downloadable version of the script.
const sample = document.querySelector("#stroke-sample");
const head = sample.querySelector("#stroke-head");
const weight = sample.querySelector("#stroke-weight");
const script = sample.querySelector("pre code");
const original = script.textContent;
const image = sample.querySelector("img");
const save = sample.querySelector("a[download]");
function showStroke() {
  const name = `stroke-${head.value}-${weight.value}`;
  const description = `${head.value} arrowheads at ${weight.value} weight`;
  const source = original.replace('"curved"', JSON.stringify(head.value))
                         .replace('"standard"', JSON.stringify(weight.value));
  script.textContent = source;
  save.href = "data:text/plain;charset=utf-8," + encodeURIComponent(source);
  save.download = name + ".R";
  image.alt = `Straight and curved paths with ${description}`;
  image.src = "img/" + name + ".png";
  sample.querySelector("output").textContent = `zstrokes("${weight.value}", head = "${head.value}")`;
}
sample.querySelector(".row").hidden = false;
sample.addEventListener("change", showStroke);
window.addEventListener("pageshow", showStroke);
showStroke();
