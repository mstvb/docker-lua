--[[

  Format Fields of a Table with Output from Docker

]]--

-- Formats and prints the fields of a table with indentation.
local function print_fields(fields, indent)
  for key, value in pairs(fields) do
    if type(value) == 'table' then
      print(string.format('%s%s:', indent, key))
      print_fields(value, indent .. '  ')
    else
      print(string.format('%s%s: %s', indent, key, tostring(value)))
    end
  end
end

-- Formats an entity (container, volume, image, etc.) and prints its fields.
local function format_entity(label, entity)
  if type(entity) ~= 'table' then
    print(string.format('No %s received.', label:lower()))
    return
  end

  print(label .. ':')
  print_fields(entity, '  ')
end

local format = {}

function format.format_container(container)
  format_entity('Container', container)
end

function format.format_volume(volume)
  format_entity('Volume', volume)
end

function format.format_image(image)
  format_entity('Image', image)
end

function format.format_output(response)
  format_entity('Response', response)
end

return format