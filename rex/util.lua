-- Util functions
local M = {}

function M.print_error(err)
    if err ~= nil then error(err) end
end

function M.dump(v, indent, seen)
  indent, seen = indent or "", seen or {}
  if type(v) ~= "table" then
    return type(v) == "string" and string.format("%q", v) or tostring(v)
  end
  if seen[v] then return "<cycle>" end
  seen[v] = true
  local keys = {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  local out = { "{" }
  for _, k in ipairs(keys) do
    out[#out + 1] = string.format("%s  [%s] = %s,", indent, M.dump(k), M.dump(v[k], indent .. "  ", seen))
  end
  out[#out + 1] = indent .. "}"
  return table.concat(out, "\n")
end

function M.active_window(rex_session)
  for _, w in ipairs(rex_session.windows) do
    if w.window_id == rex_session.active_window_id then
      return w
    end
  end
end

return M
