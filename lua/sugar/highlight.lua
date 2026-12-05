-- Highlight group helpers, for styling that follows the colorscheme.
-- fg / bg / blend return functions: colors are read when the group is set.
local Highlight = {}

---@param name string
---@return table|nil attributes of the group, links resolved
local function get(name)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false, create = false })
  return ok and not vim.tbl_isempty(hl) and hl or nil
end

---@alias Color string|fun():string #RRGGBB or "NONE"

---@param attr "fg"|"bg"
---@param groups string[] the group, then its fallbacks
---@param default? string
---@return string #RRGGBB or `default` or "NONE"
local function color(attr, groups, default)
  for _, name in ipairs(groups) do
    local hl = get(name)
    if hl and hl[attr] then
      return ("#%06x"):format(hl[attr])
    end
  end
  return default or "NONE"
end

---@param c Color
---@return string
local function resolve(c)
  return type(c) == "function" and c() or c
end

---Foreground color of `group`, else of the first fallback group that has one
---@param group string
---@param fallbacks? string[]
---@param default? string
---@return fun():string
function Highlight.fg(group, fallbacks, default)
  return function()
    return color("fg", { group, unpack(fallbacks or {}) }, default)
  end
end

---Background color of `group`, else of the first fallback group that has one
---@param group string
---@param fallbacks? string[]
---@param default? string
---@return fun():string
function Highlight.bg(group, fallbacks, default)
  return function()
    return color("bg", { group, unpack(fallbacks or {}) }, default)
  end
end

---`top` blended over `bottom`, as if `top` were transparent
---@param top Color
---@param bottom Color
---@param alpha number opacity of `top`: 0.0 - 1.0, or 0 - 100
---@return fun():string
function Highlight.blend(top, bottom, alpha)
  return function()
    local t, b = resolve(top), resolve(bottom)
    if t == "NONE" or b == "NONE" then
      return t == "NONE" and b or t
    end

    local a = alpha > 1 and alpha / 100 or alpha
    local function channel(i)
      local tc, bc = tonumber(t:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
      return math.floor(a * tc + (1 - a) * bc + 0.5)
    end
    return ("#%02x%02x%02x"):format(channel(2), channel(4), channel(6))
  end
end

---@class HighlightDef: vim.api.keyset.highlight
---@field inherit? string group whose attributes are the base of this one
---@field fg? Color
---@field bg? Color
---@field sp? Color

---Define the group `name`: the attributes of `def.inherit`, overridden by `def`
---@param name string
---@param def HighlightDef
function Highlight.set(name, def)
  local attrs = def.inherit and get(def.inherit) or {}
  for key, value in pairs(def) do
    if key ~= "inherit" then
      attrs[key] = (key == "fg" or key == "bg" or key == "sp") and resolve(value) or value
    end
  end
  vim.api.nvim_set_hl(0, name, attrs)
end

---Link the group `dest` to `source`
---@param dest string
---@param source string
function Highlight.link(dest, source)
  vim.api.nvim_set_hl(0, dest, { link = source })
end

local group = vim.api.nvim_create_augroup("SugarHighlight", { clear = true })

---Run `callback` now, and again after each `:colorscheme`
---@param callback fun(h: Highlight)
function Highlight.colorscheme(callback)
  callback(Highlight)
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      callback(Highlight)
    end,
  })
end

return Highlight
