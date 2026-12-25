--- @module json
--- JSON encoder for values placed inside a <script> element.

local M = {}

local JSON_ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }

-- The output is placed inside a <script> element, hence "<" is escaped as well.
-- Control characters are listed as a range, because %c depends on the locale and
-- can match parts of letters such as "Å".
function M.encode(val)
  local t = type(val)
  if t == "boolean" then return tostring(val) end
  if t == "number" then
    if val == math.floor(val) and math.abs(val) < 1e15 then
      return string.format("%d", val)
    end
    return tostring(val)
  end
  if t == "string" then
    return '"' .. val:gsub('[\0-\31\127"\\<]', function(c)
      return JSON_ESCAPES[c] or string.format("\\u%04x", c:byte())
    end) .. '"'
  end
  if t == "table" then
    local parts = {}
    if #val > 0 or pandoc.utils.type(val) == "List" then
      for _, v in ipairs(val) do table.insert(parts, M.encode(v)) end
      return "[" .. table.concat(parts, ",") .. "]"
    end
    local keys = {}
    for k in pairs(val) do table.insert(keys, tostring(k)) end
    table.sort(keys)
    for _, k in ipairs(keys) do
      table.insert(parts, M.encode(k) .. ":" .. M.encode(val[k]))
    end
    return "{" .. table.concat(parts, ",") .. "}"
  end
  return "null"
end

return M
