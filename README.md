# quarto-maplibre [![deploy](https://github.com/royfrancis/quarto-maplibre/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-maplibre/actions/workflows/main.yml)

A Quarto extension to add interactive MapLibre maps to HTML and RevealJS documents

![](preview.webp)

## Features

- Interactive maps with any MapLibre style
- Markers with popups, tooltips and colors
- Bootstrap Icons and images as markers
- Tilted and rotated maps
- Navigation, scale, fullscreen and location controls
- Configuration in YAML metadata or inline shortcode arguments
- MapLibre map and marker options passed straight through

## Install

- Requires Quarto >= 1.4.0
- In the root of the Quarto project, run in the terminal:

```bash
quarto add royfrancis/quarto-maplibre
```

## Usage

### YAML metadata

Define maps in the document YAML and refer to them by name:

```markdown
---
maplibre:
  mymap:
    center: [18.07, 59.33]
    zoom: 12
    style: "https://tiles.openfreemap.org/styles/liberty"
    markers:
      - position: [18.07, 59.33]
        popup: "<b>Stockholm</b>"
        color: "#e74c3c"
---

{{< maplibre mymap >}}
```

### Inline arguments

Lists and objects are written as JSON:

```markdown
{{< maplibre center="[2.35, 48.86]" zoom=13 style="https://tiles.openfreemap.org/styles/liberty" >}}
```

### Both

Inline arguments override the options of the named map:

```markdown
{{< maplibre mymap zoom=5 height="300px" >}}
```

For more examples, see the [documentation](https://royfrancis.github.io/quarto-maplibre/usage.html) and the [playground](https://royfrancis.github.io/quarto-maplibre/playground.html).

## Options

All options work in YAML and inline. Names can be written in kebab-case or camelCase, such as `max-zoom` or `maxZoom`.

### Map options

| Option | Type | Default | Description |
|---|---|---|---|
| (first argument) | string | none | Name of a map in the YAML metadata |
| `center` | list | `[0, 0]` | Center of the map as `[longitude, latitude]` |
| `zoom` | number | `1` | Initial zoom level |
| `height` | string or number | `400px` | Height of the map. Numbers are in pixels |
| `style` | string or object | MapLibre demo style | URL of a map style, or a style object |
| `bearing` | number | `0` | Rotation in degrees |
| `pitch` | number | `0` | Tilt in degrees |
| `min-zoom` | number | `0` | Lowest zoom level |
| `max-zoom` | number | `22` | Highest zoom level |
| `max-bounds` | list | none | Area that the map stays within, as `[[west, south], [east, north]]` |
| `hash` | boolean | `false` | Keep the map position in the page address |
| `scroll-zoom` | boolean | `true` | Zoom with the scroll wheel |
| `drag-pan` | boolean | `true` | Move by dragging |
| `drag-rotate` | boolean | `true` | Rotate by dragging with the right mouse button |
| `keyboard` | boolean | `true` | Move and zoom with the keyboard |
| `double-click-zoom` | boolean | `true` | Zoom with a double click |
| `touch-zoom-rotate` | boolean | `true` | Zoom and rotate with two fingers |
| `markers` | list | none | Markers, see [Marker options](#marker-options) |

Any other [MapLibre map option](https://maplibre.org/maplibre-gl-js/docs/API/type-aliases/MapOptions/), such as `max-pitch`, is passed on to the map.

### Controls

| Option | Type | Default | Description |
|---|---|---|---|
| `navigation-control` | boolean | `true` | Show the zoom buttons and the compass |
| `scale-control` | boolean | `false` | Show a scale bar |
| `fullscreen-control` | boolean | `false` | Show a fullscreen button |
| `geolocate-control` | boolean | `false` | Show a button that finds the location of the reader |

### Marker options

| Option | Type | Default | Description |
|---|---|---|---|
| `position` | list | required | Position as `[longitude, latitude]` |
| `popup` | string | none | Text or HTML shown on click |
| `tooltip` | string | none | Text shown on hover |
| `color` | string | `#3FB1CE` | CSS color of the default marker |
| `icon` | string or object | default marker | [Bootstrap Icons](https://icons.getbootstrap.com/) class such as `bi-house`, or an image |
| `icon-color` | string | dark grey | CSS color of an icon class |
| `icon-size` | number | `24` | Size of an icon class in pixels |
| `draggable` | boolean | `false` | Let the reader drag the marker |
| `rotation` | number | `0` | Rotation in degrees |
| `anchor` | string | `center` | Part of the marker placed at the position, such as `bottom` |

Any other [MapLibre marker option](https://maplibre.org/maplibre-gl-js/docs/API/type-aliases/MarkerOptions/), such as `scale` or `opacity`, is passed on to the marker.

An image in `icon` has these options:

| Option | Type | Default | Description |
|---|---|---|---|
| `url` | string | required | Path or URL of the image |
| `size` | list | `[25, 41]` | Width and height in pixels |
| `anchor` | string | `center` | Same as `anchor` of the marker |

## Limitations

- Other formats than HTML and RevealJS show nothing in place of the map
- The default style only shows countries. Use a detailed style such as `https://tiles.openfreemap.org/styles/liberty` when zooming in to cities and streets
- Bootstrap Icons are part of Quarto HTML documents, but not of RevealJS presentations. Use the default marker or an image there
- Browsers limit the number of interactive maps on a page, often to 16. The oldest maps go blank when there are more
- Quarto reads YAML text as markdown, which changes characters such as `--` and `*` in a URL or API key. Wrap such values in backticks to keep them: ``style: "`https://example.com/style.json?key=a--b`"``

## Acknowledgements

- [MapLibre GL JS](https://maplibre.org/) for the map library
- [OpenFreeMap](https://openfreemap.org/) for the map style in the examples
- [OpenStreetMap](https://www.openstreetmap.org/copyright) for the map data
- [Bootstrap Icons](https://icons.getbootstrap.com/) for the marker icons
- [Quarto](https://quarto.org/) for the publishing framework

---

2027 • Roy Francis
