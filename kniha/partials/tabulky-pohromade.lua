-- PDF: popisek tabulky zůstává u tabulky a krátká tabulka se nedělí přes stranu;
-- popisek obrázku zůstává pod obrázkem. Na text ani na DOCX filtr nesahá.
-- Popisky jsou v textu ruční odstavce („**Tabulka 5.2.** …“, „*Obrázek 5.1.* …“).

local SIRKA = 88      -- přibližný počet znaků na řádek tabulky
local NEDELIT = 18    -- tabulka do tolika řádků se drží celá, z delší aspoň začátek
local ZACATEK = 9

local function zacina(blok, slovo)
  return blok and blok.t == "Para" and pandoc.utils.stringify(blok):match("^" .. slovo .. " ") ~= nil
end

local function radku(tab)
  local w, bez = {}, 0
  for i, c in ipairs(tab.colspecs) do
    w[i] = type(c[2]) == "number" and c[2] or 0
    if w[i] == 0 then bez = bez + 1 end
  end
  local n = 0
  local function pridej(rows)
    for _, r in ipairs(rows) do
      local m = 1
      for i, b in ipairs(r.cells) do
        local z = utf8.len(pandoc.utils.stringify(b.contents)) or 0
        if (w[i] or 0) > 0 then m = math.max(m, math.ceil(z / math.max(1, w[i] * SIRKA - 2))) end
      end
      n = n + m
    end
  end
  pridej(tab.head.rows)
  for _, b in ipairs(tab.bodies) do pridej(b.body) end
  return n
end

function Blocks(bloky)
  if not FORMAT:match("latex") then return nil end
  local out = pandoc.List()
  for i, b in ipairs(bloky) do
    local dalsi = bloky[i + 1]
    if zacina(b, "Tabulka") and dalsi and dalsi.t == "Table" then
      local popisek = math.ceil((utf8.len(pandoc.utils.stringify(b)) or 80) / 85)
      local n = radku(dalsi)
      n = (n <= NEDELIT and n or ZACATEK) + popisek + 2
      out:insert(pandoc.RawBlock("latex", "\\Needspace*{" .. n .. "\\baselineskip}"))
      out:insert(b)
      out:insert(pandoc.RawBlock("latex", "\\nopagebreak"))
    elseif zacina(b, "Obrázek") and i > 1 then
      out:insert(pandoc.RawBlock("latex", "\\nopagebreak"))
      out:insert(b)
    else
      out:insert(b)
    end
  end
  return out
end
