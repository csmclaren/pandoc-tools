local stringify = pandoc.utils.stringify

local codeblock_classes = pandoc.List{}
local replace_code = false
local values = {}

local function replace(text)
  return (text:gsub("{{%s*(.-)%s*}}", values))
end

function Meta(meta)
  for name, value in pairs(meta) do
    local value_type = pandoc.utils.type(value)
    if value_type == "Inlines" or value_type == "string" or value_type == "boolean" then
      values[name] = stringify(value)
    end
  end

  local options = meta.filter_replace or {}
  replace_code = options.code == true
  codeblock_classes = pandoc.List(options.codeblocks or {}):map(stringify)
end

function Code(elem)
  if replace_code then
    elem.text = replace(elem.text)
  end

  return elem
end

function CodeBlock(elem)
  for _, class in ipairs(elem.classes) do
    if codeblock_classes:includes(class) then
      elem.text = replace(elem.text)
      break
    end
  end

  return elem
end

function Image(elem)
  elem.src = replace(elem.src)
  elem.title = replace(elem.title)
  return elem
end

function Link(elem)
  elem.target = replace(elem.target)
  elem.title = replace(elem.title)
  return elem
end

function Str(elem)
  elem.text = replace(elem.text)
  return elem
end

-- Ensure Meta is called before the others.
return {
  {Meta = Meta},
  {Code = Code, CodeBlock = CodeBlock, Image = Image, Link = Link, Str = Str}
}
