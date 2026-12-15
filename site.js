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
