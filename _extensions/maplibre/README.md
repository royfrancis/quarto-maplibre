# maplibre (developer guide)

## Purpose

The extension adds one shortcode, `maplibre`, which shows interactive MapLibre GL JS maps in HTML and RevealJS documents.

## Files

| File | Purpose |
|---|---|
| `_extension.yml` | Name, version and what the extension contributes |
| `maplibre.lua` | Entry point: checks the format, combines YAML and inline options, and returns the map or an error |
| `_modules/config.lua` | Converts YAML metadata and shortcode arguments to plain Lua values |
| `_modules/json.lua` | Encodes Lua values as JSON that is safe inside a `<script>` element |
| `_modules/render.lua` | Checks the options and builds the HTML and JavaScript of maps, markers and errors |
| `maplibre.js` | Creates a map, keeps it at the size of its container and shows a message when the style can't be loaded |
| `maplibre.css` | Styles for the map container, icons, popups and errors |
| `assets/` | MapLibre GL JS 5.24.2 |

## Design notes

- The map has the class `quarto-maplibre`. Other classes and all IDs start with `quarto-maplibre-`. Classes that start with `maplibregl-` belong to the library.
- Option names are converted from kebab-case to camelCase at the top level only. Names inside a `style` object, such as `raster-opacity`, are kept.
- Options that the extension doesn't handle itself are passed to `maplibregl.Map` or `maplibregl.Marker`.
- Quarto parses YAML strings as markdown. Text that contains HTML is written back as HTML, and popups always are.
- Marker icons are written as hidden HTML instead of being created in JavaScript. This way Quarto finds local images and copies or embeds them.
- Quarto replaces `error()` with a function that only logs. Functions that can fail return `nil` and a message instead.
- MapLibre reports invalid values only in the browser console, so positions and common numbers are checked before the map is written.
- MapLibre ignores the first size change of a map. On slides, that can be the one from hidden to visible, so `maplibre.js` also follows the size.
- Formats without JavaScript get no output.

## Update MapLibre

1. Download `maplibre-gl.js` and `maplibre-gl.css` from `https://unpkg.com/maplibre-gl@<version>/dist/` to `assets/`.
2. Change the version in the table above.
3. Build the website and check the maps on the test pages and in the presentation.

Use version 5. From version 6, MapLibre is only published as a JavaScript module, which browsers don't load when an HTML file is opened from disk.
