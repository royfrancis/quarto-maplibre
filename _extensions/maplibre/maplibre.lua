-- maplibre.lua
-- Quarto shortcode extension for interactive MapLibre GL JS maps.
-- Supports three modes:
--   1. Named label: {{< maplibre map-name >}} (config from YAML frontmatter)
--   2. Inline args: {{< maplibre center="[lng,lat]" zoom=13 height="400px" >}}
--   3. Both:        {{< maplibre map-name zoom=5 >}} (inline args override YAML)

local function load_module(path)
  return require(quarto.utils.resolve_path(path):gsub("%.lua$", ""))
end

local config = load_module("_modules/config.lua")
local render = load_module("_modules/render.lua")

local map_counter = 0

local function raw_html(html, context)
  if context == "block" then return pandoc.RawBlock("html", html) end
  return pandoc.RawInline("html", html)
end

local function add_resources()
  quarto.doc.add_html_dependency({
    name        = "quarto-maplibre",
    version     = "1.0.0",
    stylesheets = { "assets/maplibre-gl.css", "maplibre.css" },
    scripts     = { "assets/maplibre-gl.js", "maplibre.js" },
  })
end

-- Returns the HTML of the map, or nil and an error message.
local function build(args, kwargs, meta)
  local cfg = {}

  if #args > 0 then
    local label = pandoc.utils.stringify(args[1])
    local maps  = meta["maplibre"]
    if pandoc.utils.type(maps) ~= "table" then
      return nil, "no 'maplibre' key in document metadata"
    end
    if pandoc.utils.type(maps[label]) ~= "table" then
      return nil, string.format("map '%s' not found in metadata", label)
    end
    cfg = config.from_meta(maps[label])
  end

  local inline_cfg, err = config.from_kwargs(kwargs)
  if not inline_cfg then return nil, err end
  for k, v in pairs(inline_cfg) do cfg[k] = v end

  map_counter = map_counter + 1
  return render.map("quarto-maplibre-map-" .. map_counter, cfg)
end

return {
  ["maplibre"] = function(args, kwargs, meta, _, context)
    -- Interactive maps need JavaScript, other formats get no output
    if not quarto.doc.is_format("html:js") then
      return pandoc.RawInline("html", "")
    end

    add_resources()
    local html, err = build(args, kwargs, meta)
    return raw_html(html or render.error(err), context)
  end,
}
