-- Pevné mezery podle české sazby: jednopísmenné předložky a spojky (k, s, v, z, o, u, a, i)
-- nezůstanou na konci řádku a číslo se neodtrhne od slova „kapitola“, „oddíl“, „tabulka“…
-- Text v souborech se nemění, jde jen o sazbu.

local NBSP = "\u{00A0}"
local ODKAZ = { "^[Kk]apitol", "^kap%.$", "^[Oo]ddíl", "^[Pp]řílo[hz]", "^[Tt]abul", "^[Oo]bráz", "^[Ss]tudi[eí]$", "^VO$" }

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

function Inlines(inl)
  for i = 1, #inl - 2 do
    local a, m = inl[i], inl[i + 1]
    if a.t == "Str" and (m.t == "Space" or m.t == "SoftBreak") then
      local d = prvni(inl[i + 2]) or ""
      if predlozka(a.text) or (odkaz(a.text) and (d:match("^%d") or d:match("^[A-F]%f[%A]"))) then
        inl[i + 1] = pandoc.Str(NBSP)
      end
    end
  end
  return inl
end
