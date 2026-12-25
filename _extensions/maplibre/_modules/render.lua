--- @module render
--- HTML and JavaScript for maps, markers and error messages.

local M = {}

local config = require("./config")
local json = require("./json")

local DEFAULT_STYLE  = "https://demotiles.maplibre.org/style.json"
local DEFAULT_HEIGHT = "400px"

-- Options handled by the extension. Everything else is passed to the map.
local CONTROLS = {
  navigationControl = "new maplibregl.NavigationControl()",
  scaleControl      = "new maplibregl.ScaleControl()",
  fullscreenControl = "new maplibregl.FullscreenControl()",
  geolocateControl  = "new maplibregl.GeolocateControl({positionOptions:{enableHighAccuracy:true},trackUserLocation:true})",
}
local CONTROL_ORDER = { "navigationControl", "scaleControl", "fullscreenControl", "geolocateControl" }
local NOT_MAP_OPTION = { height = true, markers = true, container = true }

-- Marker keys handled by the extension. Everything else is passed to maplibregl.Marker.
local NOT_MARKER_OPTION = {
  position = true, popup = true, tooltip = true, element = true,
  icon = true, iconColor = true, iconSize = true,
}

local function html_esc(s)
  return (tostring(s)
    :gsub("&", "&amp;")
    :gsub("<", "&lt;")
    :gsub(">", "&gt;")
    :gsub('"', "&quot;"))
end

local function css_size(val)
  return type(val) == "number" and json.encode(val) .. "px" or tostring(val)
end

function M.error(msg)
  return '<span class="quarto-maplibre-error"><strong>MapLibre Error:</strong> ' .. html_esc(msg) .. '</span>'
end

-- MapLibre only reports invalid values in the browser console, so the common
-- ones are checked here. Returns an error message, or nil when valid.
local function check_position(name, val)
  if type(val) ~= "table" or #val ~= 2 or type(val[1]) ~= "number" or type(val[2]) ~= "number" then
    return string.format("%s needs to be [longitude, latitude]", name)
  end
  if math.abs(val[2]) > 90 then
    return string.format("%s has a latitude outside -90 to 90, the order is [longitude, latitude]", name)
  end
end

local function check_map(cfg)
  if cfg.center ~= nil then
    local err = check_position("'center'", cfg.center)
    if err then return err end
  end
  for _, name in ipairs({ "zoom", "bearing", "pitch" }) do
    if cfg[name] ~= nil and type(cfg[name]) ~= "number" then
      return string.format("'%s' needs to be a number", name)
    end
  end
  if cfg.markers ~= nil and (type(cfg.markers) ~= "table" or (next(cfg.markers) and not cfg.markers[1])) then
    return "'markers' needs to be a list"
  end
end

-- Quarto replaces error() with a logger that does not stop execution, so the
-- builders return nil and a message instead.

-- Returns the JS and, unless it is the default marker, HTML for its element.
local function build_marker(marker, map_id, index)
  local m = config.camel_keys(marker)
  local err = check_position(string.format("position of marker %d", index), m.position)
  if err then return nil, err end

  local opts = {}
  for k, v in pairs(m) do
    if not NOT_MARKER_OPTION[k] then opts[k] = v end
  end

  -- Icons are written as HTML rather than created in JS, so that Quarto finds
  -- local image files and copies or embeds them.
  local icon_html
  local icon_id = map_id .. "-icon-" .. index
  if type(m.icon) == "table" then
    if not m.icon.url then
      return nil, string.format("icon of marker %d needs a url", index)
    end
    local size = type(m.icon.size) == "table" and m.icon.size or { 25, 41 }
    icon_html = string.format(
      '<img id="%s" class="quarto-maplibre-image" src="%s" alt="%s" style="width:%s;height:%s;">',
      icon_id, html_esc(m.icon.url), html_esc(m.tooltip or ""),
      html_esc(css_size(size[1])), html_esc(css_size(size[2] or size[1])))
    opts.anchor = opts.anchor or m.icon.anchor
  elseif m.icon then
    icon_html = string.format(
      '<div id="%s" class="quarto-maplibre-icon"><i class="%s" style="font-size:%s;color:%s;"></i></div>',
      icon_id, html_esc(m.icon), html_esc(css_size(m.iconSize or 24)),
      html_esc(m.iconColor or "currentColor"))
  end

  local opts_js = json.encode(opts)
  if icon_html then
    opts_js = string.format("Object.assign(%s, {element: document.getElementById(%s)})",
      opts_js, json.encode(icon_id))
  end

  local js = { string.format("marker = new maplibregl.Marker(%s).setLngLat(%s).addTo(map);\n",
    opts_js, json.encode(m.position)) }
  if m.popup ~= nil then
    table.insert(js, string.format(
      "marker.setPopup(new maplibregl.Popup({offset: 25}).setHTML(%s));\n", json.encode(tostring(m.popup))))
  end
  if m.tooltip ~= nil then
    table.insert(js, string.format("marker.getElement().title = %s;\n", json.encode(tostring(m.tooltip))))
  end
  return table.concat(js), icon_html
end

-- Returns the HTML, or nil and an error message.
function M.map(map_id, cfg)
  local err = check_map(cfg)
  if err then return nil, err end

  local opts = { container = map_id, style = DEFAULT_STYLE, center = { 0, 0 }, zoom = 1 }
  for k, v in pairs(cfg) do
    if not NOT_MAP_OPTION[k] and not CONTROLS[k] then opts[k] = v end
  end

  local icons = {}
  local js = { string.format("var marker, map = quartoMaplibreMap(%s);\n", json.encode(opts)) }

  for _, name in ipairs(CONTROL_ORDER) do
    local enabled = cfg[name]
    if enabled == nil then enabled = name == "navigationControl" end
    if enabled then
      table.insert(js, string.format("map.addControl(%s);\n", CONTROLS[name]))
    end
  end

  for i, marker in ipairs(cfg.markers or {}) do
    if type(marker) ~= "table" then
      return nil, string.format("marker %d is not a set of options", i)
    end
    local marker_js, extra = build_marker(marker, map_id, i)
    if not marker_js then return nil, extra end
    if extra then table.insert(icons, extra) end
    table.insert(js, marker_js)
  end

  local html = string.format('<div id="%s" class="quarto-maplibre" style="height: %s; width: 100%%;"></div>\n',
    map_id, html_esc(css_size(cfg.height or DEFAULT_HEIGHT)))
  if #icons > 0 then
    html = html .. "<div hidden>" .. table.concat(icons) .. "</div>\n"
  end
  return html .. "<script>\n(function(){\n" .. table.concat(js) .. "})();\n</script>"
end

return M
