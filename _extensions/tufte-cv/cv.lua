--- cv.lua: fills a CV from YAML and BibTeX files.
---
---   ::: {.entries file="data/positions.yaml"}
---   ::: {.entries file="data/service.yaml" group="current"}
---   ::: {.entries file="data/talks.yaml" filter="invited" compact="true"}
---   ::: {.publications type="article" short-since="2023" exclude="key1, key2"}
---   ::: {.timeline file="data/positions.yaml" adjacent="true"}
---   ::: {.publications-by-year type="article"}
---   ::: {.only-short} / {.only-full}
---
--- The filter knows nothing about the look of the CV: it only writes calls to
--- the Typst functions (cv-entries, cv-publications, ...) that each style
--- defines in typst-template.typ.

local str = pandoc.utils.stringify
local short = false

local function read_file(path)
  local h = io.open(path, "r")
  if not h then error("cv: file not found: " .. path) end
  local s = h:read("*a"); h:close()
  return (s:gsub("\r\n", "\n"))
end

-- inlines or string -> Typst content in square brackets
local function typ(x)
  if x == nil then return "none" end
  local inl = x
  if pandoc.utils.type(x) == "Blocks" then inl = pandoc.utils.blocks_to_inlines(x) end
  if type(x) == "string" then inl = pandoc.Inlines(x) end
  if #inl == 0 then return "none" end
  local s = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inl) }), "typst")
  return "[" .. s:gsub("%s+$", "") .. "]"
end

local function raw(lines)
  return pandoc.RawBlock("typst", table.concat(lines, "\n"))
end

---------------------------------------------------------------- translations
-- cv-translations: a file with one  "text in the data": "translation"  per line.
-- Every double-quoted value of the YAML files is translated as a whole, if it is
-- listed; otherwise the known expressions it contains are replaced, longest first.
local dictionary, by_initial, reported, hints = nil, {}, {}, {}

-- words that give away a text left in the language of the data (cv-data-lang)
local stopwords = {
  en = "of the in at and for with on from to by an is are",
  it = "di del della dello dei degli delle dell il lo gli una uno nel nella nei nelle per da dal dalla al alla alle sul sulla e ed con un all",
}

local function load_translations(path, lang)
  dictionary, by_initial = {}, {}
  for w in (stopwords[lang] or ""):gmatch("%S+") do hints[w] = true end
  for line in read_file(path):gmatch("[^\n]+") do
    local a, b = line:match('^"([^"]+)":%s*"([^"]*)"%s*$')
    if a then
      dictionary[a] = b
      local k = a:sub(1, 1)
      by_initial[k] = by_initial[k] or {}
      table.insert(by_initial[k], a)
    elseif not line:match("^%s*#") and line:match("%S") then
      quarto.log.warning("cv: line not understood in " .. path .. ": " .. line)
    end
  end
  for _, t in pairs(by_initial) do table.sort(t, function(x, y) return #x > #y end) end
end

-- is there a letter or digit at byte i? (accented letters: two UTF-8 bytes)
local function is_letter(s, i, forward)
  local c = s:byte(i)
  if not c then return false end
  if c < 128 then return s:sub(i, i):match("%w") ~= nil end
  if forward then return c >= 195 and c <= 197 end
  local d = s:byte(i - 1)
  return d ~= nil and d >= 195 and d <= 197
end

local function translate(s)
  if not dictionary or not s:match("%a") then return s end
  if dictionary[s] then return dictionary[s] end
  local out, rest, i = {}, {}, 1
  while i <= #s do
    local found
    if not is_letter(s, i - 1) then
      for _, k in ipairs(by_initial[s:sub(i, i)] or {}) do
        if s:sub(i, i + #k - 1) == k and not (is_letter(k, #k) and is_letter(s, i + #k, true)) then
          found = k; break
        end
      end
    end
    if found then
      out[#out + 1] = dictionary[found]; rest[#rest + 1] = " "; i = i + #found
    else
      out[#out + 1] = s:sub(i, i); rest[#rest + 1] = s:sub(i, i); i = i + 1
    end
  end
  for w in table.concat(rest):gmatch("%a+") do
    if hints[w] and not reported[s] then
      reported[s] = true
      quarto.log.warning('cv: missing translation: "' .. s .. '"')
    end
  end
  return table.concat(out)
end

--------------------------------------------------------------------- entries
local function entries(path, all, group, filter)
  local yaml = read_file(path):gsub('"([^"\n]*)"', function(t) return '"' .. translate(t) .. '"' end)
  local meta = pandoc.read("---\n" .. yaml .. "\n---\n", "markdown").meta
  if not meta.entries then quarto.log.warning("cv: no 'entries:' in " .. path) end
  local out = {}
  for _, v in ipairs(meta.entries or {}) do
    if (all or not (short and v.short == false))
      and (not group or str(v.group or "") == group)
      and (not filter or v[filter] == true) then out[#out + 1] = v end
  end
  return out
end

-- a filter collects entries from different groups: sort them by year
local function by_date(v, filter)
  if not filter then return v end
  local t = {}
  for i, x in ipairs(v) do t[i] = { x = x, i = i, y = tonumber(str(x.when or ""):match("%d%d%d%d")) or 0 } end
  table.sort(t, function(p, q) if p.y ~= q.y then return p.y > q.y end return p.i < q.i end)
  for i, e in ipairs(t) do v[i] = e.x end
  return v
end

-- does the text already end with its own punctuation?
local function closed(x) return tostring(x ~= nil and (str(x):match("[%.?!]$") or str(x):match("…$")) ~= nil) end

local function entries_block(el)
  local a = el.attributes
  local list = by_date(entries(a.file, false, a.group, a.filter), a.filter)
  if #list == 0 then
    quarto.log.warning("cv: no entries to show from " .. a.file)
    return {}
  end
  local r = { "#cv-entries((" }
  for _, v in ipairs(list) do
    local c = {}
    for _, k in ipairs({ "when", "what", "with", "where", "note" }) do
      c[#c + 1] = k .. ": " .. typ(v[k])
    end
    c[#c + 1] = "what-closed: " .. closed(v.what)
    c[#c + 1] = "closed: " .. closed(v.where or v.with or v.what)
    c[#c + 1] = "note-closed: " .. closed(v.note)
    r[#r + 1] = "  (" .. table.concat(c, ", ") .. "),"
  end
  r[#r + 1] = "), compact: " .. tostring(a.compact == "true") .. ")"
  return raw(r)
end

-------------------------------------------------------------------- timeline
-- "2018–2026", "2021–", "2022/23", "2016–2018, 2008–2015" -> spans.
-- An academic year runs from its first to its second year.
local function spans(when)
  local t = {}
  for p in when:gsub("–", "-"):gmatch("[^,]+") do
    local a, b = p:match("(%d%d%d%d)%-(%d%d%d%d)")
    if a then t[#t + 1] = { a, b }
    elseif p:match("%d%d%d%d%-%s*$") then t[#t + 1] = { p:match("%d%d%d%d") }
    elseif p:match("%d%d%d%d/%d%d") then
      a = p:match("%d%d%d%d"); t[#t + 1] = { a, tostring(tonumber(a) + 1) }
    end
  end
  return t
end

-- "2022" or "2022-02" -> (year, month)
local function date(d)
  if not d then return "none" end
  local y, m = d:match("^(%d%d%d%d)%-(%d%d)$")
  return string.format("(%d, %s)", tonumber(y or d), m and tostring(tonumber(m)) or "none")
end

-- The timeline always shows the whole career, in the short CV too.
local function timeline_block(el)
  local a = el.attributes
  local r = { "#cv-timeline((" }
  for _, v in ipairs(entries(a.file, true, a.group)) do
    if v.label then
      local t = spans(str(v.when or ""))
      if v.start then t = { { str(v.start), v["end"] and str(v["end"]) or (t[1] and t[1][2]) } } end
      if #t == 0 then
        quarto.log.warning("cv: dates not understood: " .. str(v.when or "") .. " (use start and end)")
      else
        local c = {}
        for _, x in ipairs(t) do c[#c + 1] = "(" .. date(x[1]) .. ", " .. date(x[2]) .. ")" end
        r[#r + 1] = string.format("  (spans: (%s,), label: %s, sublabel: %s),",
          table.concat(c, ", "), typ(v.label), typ(v.sublabel))
      end
    end
  end
  r[#r + 1] = "), adjacent: " .. tostring(a.adjacent == "true") .. ")"
  return #r > 2 and raw(r) or {}
end

---------------------------------------------------------------- publications
-- One .bib file for the whole CV (cv-bib). The BibTeX entry type decides the
-- section: article, incollection, inproceedings, book, misc, collection, ...
local bib
local cache = {}

local function load_bib(path)
  if cache[path] then return cache[path] end
  local text = read_file(path)
  -- entry type and fields that Pandoc does not keep
  local kind, venue = {}, {}
  for t, k in ("\n" .. text):gmatch("\n%s*@(%a+)(%b{})") do
    local key = k:match("^{%s*([^,%s]+)")
    if key then
      kind[key] = t:lower()
      venue[key] = k:match("\n%s*booktitle%s*=%s*{([^}]*)}")
    end
  end
  -- double braces: without them Pandoc lowers the capitals in titles
  for _, f in ipairs({ "title", "booktitle", "series", "publisher" }) do
    text = text:gsub("(\n%s*" .. f .. "%s*=%s*)(%b{})", function(a, b) return a .. "{" .. b .. "}" end)
  end
  local out = {}
  for i, r in ipairs(pandoc.read(text, "biblatex").meta.references or {}) do
    local id = str(r.id)
    local year = tonumber(str(r.issued or ""):match("%d%d%d%d"))
    if not year then
      quarto.log.warning("cv: missing year in " .. id)
      year = 0
    end
    out[#out + 1] = { r = r, id = id, year = year, ord = i, kind = kind[id], venue = venue[id] }
  end
  table.sort(out, function(x, y)
    if x.year ~= y.year then return x.year > y.year end
    return x.ord < y.ord
  end)
  cache[path] = out
  return out
end

local function references(el)
  local path = el.attributes.file or bib
  if not path then error("cv: set the .bib file with cv-bib in the YAML header") end
  local t, skip, out = el.attributes.type, {}, {}
  for k in (el.attributes.exclude or ""):gmatch("[^,%s]+") do skip[k] = true end
  for _, x in ipairs(load_bib(path)) do
    if (not t or x.kind == t) and not skip[x.id] then out[#out + 1] = x end
  end
  if #out == 0 then quarto.log.warning("cv: no entries of type " .. tostring(t) .. " in " .. path) end
  return out
end

local function initials(name)
  local t = {}
  for p in name:gsub("%.(%S)", ". %1"):gmatch("%S+") do t[#t + 1] = pandoc.text.sub(p, 1, 1) .. "." end
  return table.concat(t, " ")
end

local function authors(r, and_word)
  local t = {}
  for _, a in ipairs(r.author or r.editor or {}) do
    local family = str(a.family or a.literal or "")
    local part = a["non-dropping-particle"] or a["dropping-particle"]
    if part then family = str(part) .. " " .. family end
    t[#t + 1] = (a.given and (initials(str(a.given)) .. " ") or "") .. family
  end
  if #t < 2 then return t[1] or "" end
  return table.concat(t, ", ", 1, #t - 1) .. " " .. and_word .. " " .. t[#t]
end

local function S(x) return x and str(x) or nil end

local function publications_block(el, and_word)
  local since = short and tonumber(el.attributes["short-since"] or "") or nil
  local r = { "#cv-publications((" }
  for _, x in ipairs(references(el)) do
    if not since or x.year >= since then
      local b = x.r
      local doi = S(b.DOI or b.doi)
      local article = x.kind == "article"
      local pages = S(b.page)
      if pages then
        local a, z = pages:match("^(%d+)%D+(%d+)$")
        pages = a and (a == z and a or a .. "–" .. z) or pages
        -- outside journals a single number is the total number of pages
        if not article and not a then pages = nil end
      end
      -- a volume without digits ("in press") is a status, not a volume
      local vol, status = S(b.volume), nil
      if vol and not vol:match("^[%dIVXLC]") then vol, status = nil, vol end
      r[#r + 1] = string.format(
        "  (type: %q, year: %d, authors: %s, title: %s, title-closed: %s, venue: %s, publisher: %s, volume: %s, number: %s, pages: %s, note: %s, doi: %s, status: %s, closed: %s),",
        x.kind or "misc", x.year, typ(authors(b, and_word)), typ(b.title), closed(b.title),
        typ(b["container-title"] or x.venue), typ(b.publisher), typ(vol), typ(S(b.issue or b.number)),
        typ(x.kind ~= "book" and pages or nil), typ(dictionary and b.note and translate(str(b.note)) or b.note),
        doi and string.format("%q", doi) or "none", typ(status),
        tostring(not article and (S(b.publisher) or ""):match("%.$") ~= nil))
    end
  end
  r[#r + 1] = "))"
  return #r > 2 and raw(r) or {}
end

local function by_year_block(el)
  local n, min, max = {}, 9999, 0
  for _, x in ipairs(references(el)) do
    n[x.year] = (n[x.year] or 0) + 1
    min = math.min(min, x.year); max = math.max(max, x.year)
  end
  local t = {}
  for y = min, max do t[#t + 1] = string.format("(%d, %d)", y, n[y] or 0) end
  if #t == 0 then return {} end
  return raw({ "#cv-by-year((" .. table.concat(t, ", ") .. ",), " .. typ(el.content) .. ")" })
end

local and_words = { en = "and", it = "e", fr = "et", de = "und", es = "y", pt = "e", nl = "en" }

function Pandoc(doc)
  local m = doc.meta
  bib = m["cv-bib"] and str(m["cv-bib"])
  if m["cv-translations"] then
    load_translations(str(m["cv-translations"]), str(m["cv-data-lang"] or "en"))
  end
  short = str(m["cv-version"] or "full") == "short"
  local and_word = and_words[str(m.lang or "en"):sub(1, 2)] or "and"
  return doc:walk({
    Div = function(el)
      local c = el.classes
      if c:includes("entries") then return entries_block(el) end
      if c:includes("timeline") then return timeline_block(el) end
      if c:includes("publications") then return publications_block(el, and_word) end
      if c:includes("publications-by-year") then return by_year_block(el) end
      if c:includes("only-short") then return short and el.content or {} end
      if c:includes("only-full") then return short and {} or el.content end
    end
  })
end
