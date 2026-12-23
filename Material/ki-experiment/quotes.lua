-- Typst deutet das schließende „…“ sonst als öffnendes Anführungszeichen
function Str(el)
  if not el.text:find("“") then return nil end
  local out, rest = {}, el.text
  while true do
    local i, j = rest:find("“", 1, true)
    if not i then break end
    if i > 1 then table.insert(out, pandoc.Str(rest:sub(1, i - 1))) end
    table.insert(out, pandoc.RawInline("typst", "#\"\\u{201C}\";"))
    rest = rest:sub(j + 1)
  end
  if rest ~= "" then table.insert(out, pandoc.Str(rest)) end
  return out
end
