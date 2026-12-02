-- filters/chapter-cites.lua
-- Runs Pandoc citeproc independently per top-level chapter (# Heading),
-- enabling per-chapter bibliographies and per-chapter CSL citation styles.

local function has_citations(blocks)
  local found = false
  pandoc.Pandoc(blocks):walk({
    Cite = function() found = true end
  })
  return found
end

local function has_refs_div(blocks)
  local found = false
  pandoc.Pandoc(blocks):walk({
    Div = function(el)
      if el.identifier == "refs" then found = true end
    end
  })
  return found
end

local function resolve_project_path(rel_path)
  if quarto and quarto.project and quarto.project.directory
     and not pandoc.path.is_absolute(rel_path) then
    return pandoc.path.join({quarto.project.directory, rel_path})
  end
  return rel_path
end

local function finalize_chapter_refs(blocks, prefix, bib_title, auto_inserted)
  local out = pandoc.List()
  for _, blk in ipairs(blocks) do
    local is_refs = blk.t == "Div"
      and (blk.identifier == "refs" or blk.classes:includes("csl-bib-body"))

    if is_refs then
      -- Never emit an empty #refs block (causes LaTeX "missing \item" error)
      if #blk.content > 0 then
        if auto_inserted then
          out:insert(pandoc.Header(2, bib_title, pandoc.Attr("", {"unnumbered"})))
        end
        out:insert(blk)
      end
    else
      out:insert(blk)
    end
  end

  -- Namespace IDs per chapter while preserving the leading "ref-" prefix
  -- that Pandoc's LaTeX writer requires to emit \bibitem inside CSLReferences
  return pandoc.Pandoc(out):walk({
    Div = function(el)
      if el.identifier == "refs" then
        el.identifier = prefix .. "refs"
        return el
      elseif el.identifier:match("^ref%-") then
        el.identifier = "ref-" .. prefix .. el.identifier:sub(5)
        return el
      end
    end,
    Link = function(el)
      if el.target:match("^#ref%-") then
        el.target = "#ref-" .. prefix .. el.target:sub(6)
        return el
      end
    end
  }).blocks
end

function Pandoc(doc)
  -- 1. Split document into chapter chunks at every level-1 Header
  local chunks = {}
  local current = { header = nil, blocks = {} }

  for _, blk in ipairs(doc.blocks) do
    if blk.t == "Header" and blk.level == 1 then
      if #current.blocks > 0 or current.header then
        table.insert(chunks, current)
      end
      current = { header = blk, blocks = { blk } }
    else
      table.insert(current.blocks, blk)
    end
  end
  if #current.blocks > 0 or current.header then
    table.insert(chunks, current)
  end

  -- 2. Run citeproc independently per chapter
  local out_blocks = pandoc.List()
  local any_cites = false

  for i, chunk in ipairs(chunks) do
    local csl = nil
    local bib_title = "References"

    if chunk.header then
      csl = chunk.header.attributes["csl"]
      bib_title = chunk.header.attributes["bib-title"] or bib_title
      chunk.header.attributes["csl"] = nil
      chunk.header.attributes["bib-title"] = nil
    end

    if has_citations(chunk.blocks) then
      any_cites = true

      local meta = pandoc.Meta({})
      for k, v in pairs(doc.meta) do
        meta[k] = v
      end
      if csl then
        meta["csl"] = pandoc.MetaString(resolve_project_path(csl))
      end
      meta["suppress-bibliography"] = false

      local auto_inserted = false
      if not has_refs_div(chunk.blocks) then
        table.insert(chunk.blocks, pandoc.Div({}, pandoc.Attr("refs")))
        auto_inserted = true
      end

      local processed = pandoc.utils.citeproc(pandoc.Pandoc(chunk.blocks, meta))
      local cleaned = finalize_chapter_refs(
        processed.blocks, "ch" .. i .. "-", bib_title, auto_inserted
      )
      out_blocks:extend(cleaned)
    else
      out_blocks:extend(chunk.blocks)
    end
  end

  -- Ensure Pandoc's LaTeX template defines the CSLReferences environment
  if any_cites then
    doc.meta["csl-refs"] = true
  end

  doc.blocks = out_blocks
  return doc
end
