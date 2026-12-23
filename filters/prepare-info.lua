local stringify = pandoc.utils.stringify

function Link(elem)
  if not elem.target:match("^#") and not elem.target:match("^%a[%w+.-]*:") then
    return elem.content
  end
end

function Pandoc(doc)
  local blocks = pandoc.List{}

  for _, block in ipairs(doc.blocks) do
    if block.t == "Para" and stringify(block) == "{{TOC}}" then
      if #blocks > 0 and blocks[#blocks].t == "Header" then
        blocks:remove()
      end
    else
      blocks:insert(block)
    end
  end

  doc.blocks = blocks
  return doc
end
