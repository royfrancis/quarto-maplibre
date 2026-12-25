// Creates a map that always fills its container and shows a message when its style can't be loaded.
function quartoMaplibreMap(options) {
  const map = new maplibregl.Map(options);
  let styleLoaded = false;
  let message;

  // MapLibre ignores the first size change, which is often the one that matters on slides
  new ResizeObserver(() => map.resize().redraw()).observe(map.getContainer());

  map.on("style.load", () => {
    styleLoaded = true;
    if (message) message.remove();
  });

  map.on("error", (event) => {
    // MapLibre only logs errors when nothing listens for them
    console.error(event.error);
    if (styleLoaded || message) return;
    const title = document.createElement("strong");
    title.textContent = "MapLibre Error: ";
    message = document.createElement("div");
    message.className = "quarto-maplibre-error quarto-maplibre-style-error";
    message.append(title, "the map style can't be loaded. " + event.error.message);
    map.getContainer().append(message);
  });

  return map;
}
