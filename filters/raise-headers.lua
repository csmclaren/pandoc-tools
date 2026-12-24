function Header(elem)
  if elem.level == 1 then
    return {}
  end

  elem.level = math.min(elem.level - 1, 4)
  return elem
end
