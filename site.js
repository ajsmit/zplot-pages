document.querySelectorAll("pre").forEach(pre => {
  const box = document.createElement("div"), bar = document.createElement("div");
  box.className = "snip"; bar.className = "bar";
  bar.textContent = pre.querySelector(".bash,.sh") ? "Shell" : "Code";
  const button = document.createElement("button");
  button.textContent = "Copy";
  button.onclick = async () => {
    try {
      await navigator.clipboard.writeText(pre.textContent);
      button.textContent = "Copied";
    } catch {
      const range = document.createRange();
      range.selectNodeContents(pre);
      const selection = getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      button.textContent = "Selected";
    }
    setTimeout(() => button.textContent = "Copy", 1800);
  };
  bar.append(button);
  pre.before(box); box.append(bar, pre);
});
const search = document.querySelector(".search");
if (search) {
  const query = search.querySelector("input"), group = search.querySelector("select");
  const items = Array.from(document.querySelectorAll("[data-search]"));
  function filter() {
    const words = query.value.toLowerCase().trim().split(/\s+/);
    let count = 0;
    for (const item of items) {
      item.hidden = (!!group?.value && item.dataset.group !== group.value) ||
        !words.every(word => item.dataset.search.includes(word));
      if (!item.hidden) count++;
    }
    search.querySelector("output").textContent = count ? count + " of " + items.length : "No matches";
  }
  search.addEventListener("input",filter);
  search.querySelector("button").onclick = () => {
    query.value = ""; if(group) group.value = ""; filter(); query.focus();
  };
  window.addEventListener("pageshow",filter);
  filter();
}

const comparison = document.querySelector("#rift-compare");
if (comparison) {
  const pair = comparison.querySelector(".rift-pair");
  const choice = comparison.querySelector("select");
  const range = comparison.querySelector("input");
  const names = {A: "Local shading", B: "Direct shadows", C: "Shadows and reduced skylight"};
  function showPair() {
    const [left, right] = choice.value;
    for (const image of pair.querySelectorAll("img")) {
      const id = image.dataset.view;
      image.hidden = id !== left && id !== right;
      image.style.clipPath = id === left
        ? "inset(0 calc(100% - var(--divider)) 0 0)"
        : "inset(0 0 0 var(--divider))";
    }
    const labels = comparison.querySelectorAll("strong");
    labels[0].textContent = left + " · " + names[left];
    labels[1].textContent = right + " · " + names[right];
  }
  function position() {
    pair.style.setProperty("--divider", range.value + "%");
  }
  function drag(event) {
    const bounds = pair.getBoundingClientRect();
    range.value = 100 * (event.clientX - bounds.left) / bounds.width;
    position();
  }
  pair.addEventListener("pointerdown", event => {
    pair.setPointerCapture(event.pointerId);
    drag(event);
  });
  pair.addEventListener("pointermove", event => {
    if (pair.hasPointerCapture(event.pointerId)) drag(event);
  });
  range.addEventListener("input", position);
  choice.addEventListener("change", showPair);
  showPair();
  position();
  comparison.hidden = false;
}

const ringFilm = document.getElementById("ring-film");
if (ringFilm) {
  const image = document.querySelector('figure img[src$="/agulhas-ring.png"]');
  const still = image.src;
  ringFilm.addEventListener("click", () => {
    const play = ringFilm.getAttribute("aria-pressed") !== "true";
    image.src = play ? still.replace(/\.png$/, ".apng") : still;
    image.parentElement.href = image.src;
    ringFilm.setAttribute("aria-pressed", String(play));
    ringFilm.textContent = play ? "Return to 8 July" : "Play 60 days";
  });
}
