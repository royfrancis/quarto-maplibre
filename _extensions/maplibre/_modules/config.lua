--- @module config
--- Conversion of YAML metadata and shortcode arguments to plain Lua values.

local M = {}

local function camel(key)
  return (key:gsub("%-(%a)", string.upper))
end

function M.camel_keys(tbl)
  local result = {}
  for k, v in pairs(tbl) do result[camel(tostring(k))] = v end
  return result
end

-- Convert "true", "false" and decimal numbers to their native types.
local function scalar(s)
  if s == "true"  then return true  end
  if s == "false" then return false end
  if s:match("^[+-]?[%d.]+$") or s:match("^[+-]?[%d.]+[eE][+-]?%d+$") then
    return tonumber(s) or s
  end
  return s
end

local function to_html(val)
  local blocks = pandoc.utils.type(val) == "Inlines" and { pandoc.Plain(val) } or val
  return (pandoc.write(pandoc.Pandoc(blocks), "html"):gsub("%s+$", ""))
end

local function has_raw_html(val)
  local found = false
  local function check(el)
    if el.format:match("^html") then found = true end
  end
  val:walk({ RawInline = check, RawBlock = check })
  return found
end

-- Recursively convert YAML metadata to plain Lua values. Keys are kept as is.
local function from_meta(val)
  local t = pandoc.utils.type(val)
  if t == "Inlines" or t == "Blocks" then
    -- Stringify drops raw HTML, so text with markup is written as HTML
    if has_raw_html(val) then return to_html(val) end
    return scalar(pandoc.utils.stringify(val))
  elseif t == "List" then
    local result = pandoc.List({})
    for _, item in ipairs(val) do result:insert(from_meta(item)) end
    return result
  elseif t == "table" then
    local result = {}
    for k, v in pairs(val) do result[k] = from_meta(v) end
    return result
  elseif t == "string" then
    return scalar(val)
  end
  return val
end

function M.from_meta(map_meta)
  local cfg = M.camel_keys(from_meta(map_meta))
  -- Popups are HTML, so any markdown formatting is kept
  if type(cfg.markers) == "table" then
    for i, marker_meta in ipairs(map_meta.markers) do
      local popup = type(marker_meta) == "table" and marker_meta.popup
      local t = pandoc.utils.type(popup)
      if t == "Inlines" or t == "Blocks" then cfg.markers[i].popup = to_html(popup) end
    end
  end
  return cfg
end

-- Returns the config, or nil and an error message.
function M.from_kwargs(kwargs)
  local cfg = {}
  for key, value in pairs(kwargs) do
    local s = pandoc.utils.stringify(value)
    if s:match("^%s*[%[{]") then
      local ok, parsed = pcall(pandoc.json.decode, s, false)
      if not ok or type(parsed) ~= "table" then
        return nil, string.format("'%s' is not valid JSON: %s", key, s)
      end
      cfg[camel(key)] = parsed
    elseif s ~= "" then
      cfg[camel(key)] = scalar(s)
    end
  end
  return cfg
end

return M
