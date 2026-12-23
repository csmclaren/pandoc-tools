local exclude_pattern = nil
local excluded_level = nil
local path = {}
local root = pandoc.BulletList{}

function Meta(meta)
  if meta.filter_toc_exclude_pattern then
    exclude_pattern = pandoc.utils.stringify(meta.filter_toc_exclude_pattern)
  end
  return meta
end

function Header(elem)
  local id = elem.identifier
  local level = elem.level

  if level == 1 then
    excluded_level = nil
    return nil
  end

  if excluded_level and level > excluded_level then
    return nil
  end

  excluded_level = nil

  if exclude_pattern and string.match(id, exclude_pattern) then
    excluded_level = level
    return nil
  end

  level = level - 1

  while level < #path + 1 do
    table.remove(path)
  end

  local text = pandoc.utils.stringify(elem.content)
  -- Strip non-ASCII
  text = text:gsub("[^\x00-\x7F]", "")
  -- Trim whitespace
  text = text:match("^%s*(.-)%s*$")

  local item = {pandoc.Link(text, "#" .. id), pandoc.BulletList{}}

  if level == #path + 1 then
    if #path >= 1 then
      table.insert(path[#path][2].content, item)
    else
      table.insert(root.content, item)
    end
    table.insert(path, item)
  else
    -- Ignore headers that descend too quickly
    -- (i.e., by more than one level deeper than the parent);
    -- otherwise, we would need to insert anonymous scaffolding nodes to support them.
  end

  return nil
end

function Pandoc(doc)
  for i, block in ipairs(doc.blocks) do
    if block.t == "Para" and #block.c == 1 and block.c[1].t == "Str" and block.c[1].text == "{{TOC}}" then
      doc.blocks[i] = root
    end
  end

  return doc
end

-- Ensure Meta is called before Header.
return {
  {Meta = Meta},
  {Header = Header},
  {Pandoc = Pandoc}
}
