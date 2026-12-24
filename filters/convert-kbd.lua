function RawInline(elem)
  if FORMAT ~= "texinfo" or elem.format ~= "html" then
    return nil
  end

  if elem.text:match("^<kbd[%s>]") then
    return pandoc.RawInline("texinfo", "@kbd{")
  elseif elem.text == "</kbd>" then
    return pandoc.RawInline("texinfo", "}")
  end
end
