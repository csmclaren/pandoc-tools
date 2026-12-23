local stringify = pandoc.utils.stringify

local exclude_pattern
local excluded_level
local root = pandoc.BulletList{}
local path = pandoc.List{root}

function Meta(meta)
  local options = meta.filter_toc or {}

  if options.exclude_pattern then
    exclude_pattern = stringify(options.exclude_pattern)
  end
end

function Header(elem)
  if elem.level == 1 then
    excluded_level = nil
    return nil
  end

  if excluded_level and elem.level > excluded_level then
    return nil
  end

  excluded_level = nil

  if exclude_pattern and elem.identifier:match(exclude_pattern) then
    excluded_level = elem.level
    return nil
  end

  local depth = elem.level - 1

  while #path > depth do
    path:remove()
  end

  if #path < depth then
    return nil
  end

  local link = pandoc.Link(stringify(elem), "#" .. elem.identifier)
  local children = pandoc.BulletList{}

  path[#path].content:insert({link, children})
  path:insert(children)
end

function Para(elem)
  if stringify(elem) == "{{TOC}}" then
    return root
  end
end

return {
  {Meta = Meta},
  {Header = Header},
  {Para = Para}
}
