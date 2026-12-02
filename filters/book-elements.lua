-- Portable indexing:
--   [Lisp]{.index}
--   [Recursion]{.index entry="Functions!Recursion"}
--   []{.index entry="Invisible topic marker"}
function Span(el)
  if el.classes:includes("index") then
    local entry = el.attributes["entry"] or pandoc.utils.stringify(el.content)
    if quarto.doc.is_format("latex") then
      local out = pandoc.List(el.content)
      out:insert(pandoc.RawInline("latex", "\\index{" .. entry .. "}"))
      return out
    else
      -- Keep visible text cleanly in EPUB and HTML
      return el.content
    end
  end
end

-- Portable scene breaks and anthology chapter authors:
--   ::: {.scenebreak}
--   :::
--
--   ::: {.chapterauthor}
--   Jane Doe
--   :::
function Div(el)
  if el.classes:includes("scenebreak") then
    if quarto.doc.is_format("latex") then
      return pandoc.RawBlock("latex", "\\scenebreak")
    else
      return pandoc.RawBlock("html", '<p class="scenebreak" aria-hidden="true">*&emsp;*&emsp;*</p>')
    end
  end

  if el.classes:includes("chapterauthor") then
    local name = pandoc.utils.stringify(el.content)
    if quarto.doc.is_format("latex") then
      return pandoc.RawBlock("latex", "\\chapterauthor{" .. name .. "}")
    else
      return pandoc.RawBlock("html", '<p class="chapterauthor">' .. name .. "</p>")
    end
  end
end

-- Optional: turns plain Markdown *** into the same dinkus
function HorizontalRule()
  if quarto.doc.is_format("latex") then
    return pandoc.RawBlock("latex", "\\scenebreak")
  else
    return pandoc.RawBlock("html", '<p class="scenebreak" aria-hidden="true">*&emsp;*&emsp;*</p>')
  end
end
