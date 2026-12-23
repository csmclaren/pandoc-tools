function Link(elem)
  if not elem.target:match("^#") and not elem.target:match("^%a[%w+.-]*:") then
    return elem.content
  end
end

function Pandoc(doc)
  local blocks = {}

  for _, block in ipairs(doc.blocks) do
    if block.t == "Para" and #block.c == 1 and block.c[1].t == "Str" and block.c[1].text == "{{TOC}}" then
      if #blocks > 0 and blocks[#blocks].t == "Header" then
        table.remove(blocks)
      end
    else
      table.insert(blocks, block)
    end
  end

  doc.blocks = blocks
  return doc
end
