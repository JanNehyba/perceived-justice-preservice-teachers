-- Pevné mezery podle české sazby: jednopísmenné předložky a spojky (k, s, v, z, o, u, a, i)
-- nezůstanou na konci řádku a číslo se neodtrhne od slova „kapitola“, „oddíl“, „tabulka“…
-- Text v souborech se nemění, jde jen o sazbu.

local NBSP = "\u{00A0}"
local ODKAZ = { "^[Kk]apitol", "^kap%.$", "^[Oo]ddíl", "^[Pp]řílo[hz]", "^[Tt]abul", "^[Oo]bráz", "^[Ss]tudi[eí]$", "^[Pp]olož", "^VO$", "^č%.$", "^s%.$" }

local function predlozka(s)
  s = s:gsub("^[%(„\"‚]+", "")
  return s:match("^[ksvzouaiKSVZOUAI]$") ~= nil
end

local function odkaz(s)
  s = s:gsub("^[%(„]+", "")
  for _, v in ipairs(ODKAZ) do if s:match(v) then return true end end
  return false
end

local function prvni(el)
  if not el then return nil end
  if el.t == "Str" then return el.text end
  if el.content and el.content[1] then return prvni(el.content[1]) end
  return nil
end

-- značky n, κ, α, OR, IS před rovnítkem a číslo před %
local ZNACKY = { n = true, g = true, ["κ"] = true, ["α"] = true, OR = true, AC1 = true, CFI = true, RMSEA = true, SRMR = true, IS = true, AI = true, VO = true, SEL = true, PBIS = true, NVC = true, CFA = true, ESEM = true, IVP = true }
local function znacka(s) s = s:gsub("^[%(]+", ""); return ZNACKY[s] == true end
-- „1 359“ se nerozdělí a číslo zůstane u počítaného slova („315 studentů“, IJP: Zalomení řádků), řádek nezačíná rovnítkem
local function tisice(a, d) return a:match("^[^%d,]*%d%d?%d?$") ~= nil and d:match("^%d%d%d%f[^%d]") ~= nil end
local function pocet(a, d) return a:match("^%(?%d%d?%d?$") ~= nil and d:match("^[a-z\195-\197]") ~= nil end

-- statistické značky kurzívou podle APA 7 (sekce 6.44): n = 744, p < 0,001, M = 5,50; řecká písmena a zkratky (CFI, OR) stojatě
local KURZIVA = { n = true, N = true, p = true, r = true, d = true, M = true, SD = true, Mdn = true, V = true, Z = true, g = true }
local function kurziva(inl)
  local out = pandoc.List()
  for i, el in ipairs(inl) do
    local dal, za = inl[i + 1], inl[i + 2]
    local pred, jadro, po = nil, nil, nil
    if el.t == "Str" then
      pred, jadro, po = el.text:match("^([%(%[|]*)(%a+)(|?)$")
      if not jadro then pred, jadro, po = el.text:match("^(„)(%a+)(|?)$") end
    end
    if jadro and KURZIVA[jadro] and dal and (dal.t == "Space" or dal.t == "SoftBreak" or (dal.t == "Str" and dal.text == NBSP))
      and za and za.t == "Str" and za.text:match("^[=<>≥≤]") then
      if pred ~= "" then out:insert(pandoc.Str(pred)) end
      out:insert(pandoc.Emph({ pandoc.Str(jadro) }))
      if po ~= "" then out:insert(pandoc.Str(po)) end
    else out:insert(el) end
  end
  return out
end

function Inlines(puvodni)
  -- kontrolní komentáře <!-- … --> do sazby nepatří a oddělovaly by číslo od jednotky
  local inl = pandoc.List()
  for _, el in ipairs(puvodni) do
    local komentar = el.t == "RawInline" and el.format:match("html") and el.text:match("^<!%-%-")
    local dvojita = (el.t == "Space" or el.t == "SoftBreak") and #inl > 0 and (inl[#inl].t == "Space" or inl[#inl].t == "SoftBreak")
    if not komentar and not dvojita then inl:insert(el) end
  end
  inl = kurziva(inl)
  for i = 1, #inl - 2 do
    local a, m = inl[i], inl[i + 1]
    -- značka kurzívou: „n = 744“ se nezalomí
    if a.t == "Emph" and #a.content == 1 and a.content[1].t == "Str" and KURZIVA[a.content[1].text] and (m.t == "Space" or m.t == "SoftBreak") then
      inl[i + 1] = pandoc.Str(NBSP)
    end
    if a.t == "Str" and (m.t == "Space" or m.t == "SoftBreak") then
      local d = prvni(inl[i + 2]) or ""
      if predlozka(a.text) or (odkaz(a.text) and (d:match("^%d") or d:match("^[A-F]%f[%A]"))) then
        inl[i + 1] = pandoc.Str(NBSP)
      elseif (a.text:match("%d$") and d:match("^%%")) or tisice(a.text, d) or pocet(a.text, d) or d == "=" or (znacka(a.text) and d:match("^=")) or ((a.text == "=" or a.text == "<") and d:match("^[%d−]")) then
        inl[i + 1] = pandoc.Str(NBSP)
      end
    end
  end
  return inl
end

-- názvy se spojovníkem (gpt-4o, Edustories-en, Clunies-Ross) se na konci řádku netrhají, jinak by se spojovník musel opakovat (IJP: Spojovník)
function Str(el)
  if not FORMAT:match("latex") or el.text:match("/") or #el.text > 34 then return nil end
  if el.text:match("%a%-%d") or el.text:match("%-en%f[%A]") or el.text:match("%-k%d") or el.text:match("%u%l+%-%u%l+") or el.text:match("%u%u%-%u%u") or el.text:match("lži%-") then return pandoc.RawInline("latex", "\\mbox{" .. el.text:gsub("([%%&#$_{}])", "\\%1") .. "}") end
end

-- v buňkách tabulek zůstane číslo u svého slova
function Table(t)
  return t:walk({ Inlines = function(inl)
    for i = 1, #inl - 2 do
      if inl[i].t == "Str" and inl[i].text:match("^%(?%d%d?%d?$") and inl[i + 1].t == "Space" and inl[i + 2].t == "Str" and inl[i + 2].text:match("^[a-z\195-\197]") then inl[i + 1] = pandoc.Str(NBSP) end
    end
    return inl
  end })
end
