-- Tabulky a grafy v PDF podle APA 7 (apastyle.apa.org, Table setup a Figure setup). Soubor je v obou knihách stejný.
-- 1. Záhlaví sloupců na střed, první sloupec vlevo, ostatní buňky na střed; delší text vlevo.
-- 2. Tabulka zabírá celou šířku sazby a šířky sloupců se spočítají z obsahu, aby se zbytečně nelámaly řádky.
-- 3. Čísla ve sloupci stojí desetinnou čárkou pod sebou.
-- 4. Popisek zůstává u tabulky a krátká tabulka se nedělí přes stranu.
-- 5. Grafy se vkládají vektorově.
-- Na text ani na DOCX filtr nesahá. Popisky rozkládá build.sh: odstavec s číslem, odstavec s názvem, tabulka, poznámka.

local ZNAKU = 87      -- kolik znaků písma tabulky se vejde na řádek přes celou šířku
local ZNAKU_MALE = 96 -- totéž u tabulky s \\footnotesize
local OKRAJ = 2.4     -- mezera mezi sloupci ve znacích
local TEXT = 18       -- slovní sloupec s delšími buňkami se zarovnává vlevo
local NEDELIT = 24    -- tabulka vysoká do tolika řádků textu se drží celá, z delší aspoň začátek
local ZACATEK = 8

local function holy(b) return (pandoc.utils.stringify(b):gsub("\u{00A0}", " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")) end
local function delka(s) return utf8.len(s) or #s end
local function slovo(s)
  local m = 0
  s = s:gsub("(%d) ([A-Za-z\195-\197])", "%1_%2")   -- číslo drží u jednotky
  for w in s:gmatch("[^ ]+") do
    -- slova se spojovníkem nebo pomlčkou se smějí zalomit za ní
    for c in (w:gsub("–", "–\0"):gsub("/", "/\0")):gmatch("[^%z]+") do m = math.max(m, delka(c)) end
  end
  return m
end

local function radky_tela(tab)
  local r = {}
  for _, b in ipairs(tab.bodies) do for _, x in ipairs(b.body) do r[#r + 1] = x end end
  return r
end

-- „−0,134“, „1 855“, „79 %“ → znaménko, celá část, desetinná část, procento
local function cislo(s)
  s = s:gsub("−", "-")
  local z, c, d, p = s:match("^(%-?)(%d[%d ]*)(,?%d*)( ?%%?)$")
  if not c then return nil end
  return { z = z, c = c:gsub(" $", ""), d = d, p = p:match("%%") and "\u{00A0}%" or "" }
end

local function nadpisovy(r)   -- řádek, který jen nadepisuje skupinu: vyplněná je první buňka
  if #r.cells < 2 or holy(r.cells[1].contents) == "" then return false end
  for i = 2, #r.cells do if holy(r.cells[i].contents) ~= "" then return false end end
  return true
end

local function vysky(radky, w)   -- počet řádků textu v každém řádku tabulky
  local n = {}
  for k, r in ipairs(radky) do
    local m = 1
    for i, l in ipairs(r) do m = math.max(m, math.ceil(l / w[i])) end
    n[k] = m
  end
  return n
end

local function sirky(tab, telo, znaku)
  local ns = #tab.colspecs
  local C = znaku - OKRAJ * (ns - 1)
  local radky, min, nat, maxtelo, slovni = {}, {}, {}, {}, {}
  for i = 1, ns do min[i], nat[i], maxtelo[i], slovni[i] = 3, 3, 0, false end
  local function pridej(r, hlava)
    if nadpisovy(r) and not hlava then return end
    local l = {}
    for i, c in ipairs(r.cells) do
      local s = holy(c.contents); l[i] = delka(s)
      local tucne = c.contents[1] and c.contents[1].content and c.contents[1].content[1] and c.contents[1].content[1].t == "Strong"
      min[i] = math.max(min[i], slovo(s) + 1)
      if hlava then nat[i] = math.max(nat[i], slovo(s) + 1)
      else nat[i] = math.max(nat[i], delka(s) + 1); maxtelo[i] = math.max(maxtelo[i], delka(s) + (tucne and 2 or 0))
        if s:match("^[A-Za-z\195-\197]") or delka(s) > 30 then slovni[i] = true end end
    end
    radky[#radky + 1] = l
  end
  for _, r in ipairs(tab.head.rows) do pridej(r, true) end
  for _, r in ipairs(telo) do pridej(r, false) end
  local w, soucet = {}, 0
  local prirozene = 0
  for i = 1, ns do prirozene = prirozene + nat[i] end
  -- krátké buňky (čísla) a krátké názvy řádků se nelámou, dlouhé texty začínají na nejdelším slově
  local function zacni(cely_prvni, cisla)
    soucet = 0
    for i = 1, ns do
      if prirozene <= C then w[i] = nat[i]
      elseif cisla and (not slovni[i] or (cely_prvni and i == 1 and maxtelo[i] <= 32)) then w[i] = math.max(min[i], maxtelo[i] + 1)
      else w[i] = min[i] end
      soucet = soucet + w[i]
    end
    return soucet <= C
  end
  if not zacni(true, true) and not zacni(false, true) then zacni(false, false) end
  while soucet < C do
    -- znak navíc dostane sloupec, který dělá řádky vysokými
    local v, tlak, kdo = vysky(radky, w), {}, nil
    for i = 1, ns do tlak[i] = 0 end
    for k, r in ipairs(radky) do
      if v[k] > 1 then for i, l in ipairs(r) do if math.ceil(l / w[i]) == v[k] then tlak[i] = tlak[i] + l / (w[i] * w[i]) end end end
    end
    for i = 1, ns do if tlak[i] > 0 and (not kdo or tlak[i] > tlak[kdo]) then kdo = i end end
    if kdo then w[kdo] = w[kdo] + 1; soucet = soucet + 1
    else local d = (C - soucet) / ns; for i = 1, ns do w[i] = w[i] + d end; soucet = C end
  end
  for i = 1, ns do slovni[i] = slovni[i] and maxtelo[i] > TEXT end
  return w, soucet, slovni, vysky(radky, w)
end

local function uprav(tab, znaku, male)
  local telo = radky_tela(tab)
  local ns = #tab.colspecs
  local w, soucet, slovni, v = sirky(tab, telo, znaku)
  local skupina = {}
  for k, r in ipairs(telo) do skupina[k] = nadpisovy(r) end
  local cs = {}
  for i = 1, ns do
    local zar = (i == 1 or slovni[i]) and pandoc.AlignLeft or pandoc.AlignCenter
    cs[i] = { zar, w[i] / soucet }
    -- čistě číselný sloupec: stejný počet míst před čárkou i za ní, minus mimo šířku čísla
    if i > 1 then
      local cis, vse, mc, md = {}, true, "", ""
      for k, r in ipairs(telo) do
        local c = r.cells[i]
        local s = c and holy(c.contents) or ""
        if s ~= "" and s ~= "–" then
          local n = cislo(s)
          if not n then vse = false; break end
          n.tucne = c.contents[1] and c.contents[1].content and c.contents[1].content[1] and c.contents[1].content[1].t == "Strong"
          cis[k] = n
          if #n.c > #mc then mc = n.c end
          if #n.d > #md then md = n.d end
        end
      end
      if vse then
        for k, n in pairs(cis) do
          local vpredu = mc:sub(1, #mc - #n.c):gsub("%d", "0"):gsub(" ", "\u{00A0}")
          local vzadu = md:sub(#n.d + 1):gsub("%d", "0")
          local t = (vpredu ~= "" and "\\phantom{" .. vpredu .. "}" or "") .. (n.z ~= "" and "\\llap{−}" or "")
            .. n.c:gsub(" ", "\u{00A0}") .. n.d
          if n.tucne then t = "\\textbf{" .. t .. "}" end
          t = t .. (vzadu ~= "" and "\\phantom{" .. vzadu .. "}" or "") .. n.p:gsub("%%", "\\%%")
          telo[k].cells[i].contents = { pandoc.Plain({ pandoc.RawInline("latex", t) }) }
        end
      end
    end
  end
  tab.colspecs = cs
  for _, r in ipairs(tab.head.rows) do for _, c in ipairs(r.cells) do
    c.alignment = pandoc.AlignCenter
    -- „95% IS“ v záhlaví drží pohromadě
    c.contents = c.contents:walk({ Inlines = function(inl)
      for q = 1, #inl - 1 do
        if inl[q].t == "Str" and inl[q].text:match("%%$") and inl[q + 1].t == "Space" then inl[q + 1] = pandoc.Str("\u{00A0}") end
      end
      return inl
    end })
  end end
  local kolikaty = 0
  for _, b in ipairs(tab.bodies) do
    for k, r in ipairs(b.body) do
      kolikaty = kolikaty + 1
      if skupina[kolikaty] then
        local c = r.cells[1]; c.col_span = ns; c.alignment = pandoc.AlignLeft; r.cells = { c }; b.body[k] = r
      elseif kolikaty > 1 and skupina[kolikaty - 1] then
        -- nadpis skupiny nezůstane sám na konci strany
        local c = r.cells[1]
        if c.contents[1] and c.contents[1].content then c.contents[1].content:insert(1, pandoc.RawInline("latex", "\\noalign{\\penalty10000}")); r.cells[1] = c; b.body[k] = r end
      end
    end
  end
  -- výška v řádcích základního textu: řádek tabulky je nižší, mezi řádky je malá mezera
  local n = 0
  for _, x in ipairs(v) do n = n + x * (male and 0.61 or 0.68) + 0.16 end
  return tab, n
end

-- samostatný odstavec s číslem podle APA: „Tabulka 7.2“
local function cislo_tabulky(b)
  return b and b.t == "Para" and pandoc.utils.stringify(b):match("^Tabulka [%w%.]+$") ~= nil
end

function Blocks(bloky)
  if not FORMAT:match("latex") then return nil end
  local vyska = {}
  for i, b in ipairs(bloky) do
    if b.t == "Table" then
      local pred = bloky[i - 1]
      local male = pred and pred.t == "RawBlock" and pred.text:match("footnotesize")
      bloky[i], vyska[i] = uprav(b, male and ZNAKU_MALE or ZNAKU, male)
    end
  end
  local out, drz = pandoc.List(), {}
  for i, b in ipairs(bloky) do
    if cislo_tabulky(b) then
      local nazev, j = bloky[i + 1], i + 2
      -- mezi názvem a tabulkou smí být příkaz na menší písmo (\\footnotesize)
      if bloky[j] and bloky[j].t == "RawBlock" then j = j + 1 end
      if nazev and vyska[j] then
        local popisek = 1 + math.ceil((utf8.len(pandoc.utils.stringify(nazev)) or 80) / 85)
        -- k výšce patří i poznámka pod tabulkou (v build.sh je mezi dvěma příkazy na menší písmo)
        local pozn = 0
        for q = j + 1, j + 3 do
          local x = bloky[q]
          if x and x.t == "Para" and pandoc.utils.stringify(x):match("^Poznámka%.") then
            pozn = math.ceil(delka(pandoc.utils.stringify(x)) / 88) * 0.7; break
          end
        end
        local cela = vyska[j] + pozn
        local n = string.format("%.1f", (cela <= NEDELIT and cela or ZACATEK) + popisek + 0.6)
        out:insert(pandoc.RawBlock("latex", "\\Needspace*{" .. n .. "\\baselineskip}"))
        for k = i, j - 1 do drz[k] = true end
      end
    end
    out:insert(b)
    if drz[i] then out:insert(pandoc.RawBlock("latex", cislo_tabulky(b) and "\\nopagebreak\\vspace{-0.4\\baselineskip}" or "\\nopagebreak")) end
  end
  return out
end

-- grafy do PDF vektorově: vedle PNG leží stejnojmenné PDF ze stejného skriptu
function Image(img)
  if not FORMAT:match("latex") then return nil end
  local pdf = img.src:gsub("%.png$", ".pdf")
  if pdf ~= img.src then
    local f = io.open(pdf, "rb")
    if f then f:close(); img.src = pdf; return img end
  end
end
