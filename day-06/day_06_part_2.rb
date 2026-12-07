class Light
  attr_reader :id
  attr_accessor :connections, :x, :y

  def initialize(id)
    @id = id
    @connections = Set.new
  end
end

def get_light(id)
  @lights[id] ||= Light.new(id)
end

def wire_up_lights(instruction_manual_lines)
  instruction_manual_lines.each do |instruction_manual_line|
    split_line = instruction_manual_line.split('-')

    id = split_line[0]
    connected_light_ids = split_line[1].split(',')

    connected_light_ids.each do |connected_light_id|
      get_light(id).connections.add(get_light(connected_light_id))
      get_light(connected_light_id).connections.add(get_light(id))
    end
  end
end

def shift_grid_to_align_light_1
  delta_x = 47 - @lights['1'].x
  delta_y = 30 - @lights['1'].y

  @lights.values.each do |light|
    light.x += delta_x
    light.y += delta_y
  end
end

def assign_top_row_x_y_coordinates(corner_variant, direction_variant)
  corner_light = @lights.values.select { |light| light.connections.count == 2 }[corner_variant]
  corner_light.x = 0
  corner_light.y = 0

  adjacent_top_row_light = corner_light.connections.select { |light| light.connections.count == 3 && light.x.nil? }[direction_variant]
  adjacent_top_row_light.x = 1
  adjacent_top_row_light.y = 0

  previous_light = adjacent_top_row_light
  x = 2
  while true
    adjacent_top_row_light = previous_light.connections.find { |light| light.connections.count == 3 && light.x.nil? }
    break if adjacent_top_row_light.nil?

    adjacent_top_row_light.x = x
    adjacent_top_row_light.y = 0
    x += 1
    previous_light = adjacent_top_row_light
  end

  other_top_corner_light = previous_light.connections.find { |light| light.connections.count == 2 }
  other_top_corner_light.x = x
  other_top_corner_light.y = 0
end

def assign_next_row_coordinates(y)
  previous_row_x_0_light = @lights.values.find { |light| light.y == (y - 1) && light.x == 0 }
  this_row_x_0_light = @lights.values.find { |light| light.y.nil? && light.connections.any? { |connected_light| connected_light == previous_row_x_0_light }}
  return false if this_row_x_0_light.nil?

  this_row_x_0_light.x = 0
  this_row_x_0_light.y = y

  x = 1
  previous_light = this_row_x_0_light
  while true
    adjacent_same_row_light = previous_light.connections.find { |light| light.y.nil? && light.connections.any? { |connected_light| connected_light.y == (y - 1)}}
    break if adjacent_same_row_light.nil?

    adjacent_same_row_light.x = x
    adjacent_same_row_light.y = y
    x += 1
    previous_light = adjacent_same_row_light
  end

  true
end

def reset_light_grid_x_y
  @lights.values.each do |light|
    light.x = nil
    light.y = nil
  end
end

def assign_x_y_coordinates(corner_variant, direction_variant)
  reset_light_grid_x_y
  assign_top_row_x_y_coordinates(corner_variant, direction_variant)

  y = 1
  while true
    return unless assign_next_row_coordinates(y)
    y += 1
  end
end

@lights = {}
instruction_manual_lines = File.readlines('day-06/input.txt').map(&:strip)
wire_up_lights(instruction_manual_lines)

# There are 8 possible orientations of the grid:
# - 0-3: Rotated at 0, 90, 180, and 270 degrees
# - 4-7: Mirror the grid (i.e. flip it over), then apply those same 4 rotations
#
# The way my assign_x_y_coordinates method works, I'm (1) picking an arbitrary any
# one of the four corners (designating that as point x=0, y=0); then (2) going along
# the edge from there in an arbitrary any one of the two possible directions (and
# designating that direction as the y=0 top row of the grid).
#
# If instead of picking arbitrarily, I loop through each possibility, that gives
# me the 4*2 = 8 possible variations of the grid, without needing to actually implement
# a rotation algorithm!
#
# Then, I just need to shift the entire grid horizontally and vertically such that
# light ID 1 matches the (47,30) coordinate from the problem statement. If lights
# 2 and 3 then line up too, then the grid is oriented and positioned correctly, and
# I can just return the coordinates of light ID 2026.

(0..3).each do |corner_variant|
  (0..1).each do |direction_variant|
    assign_x_y_coordinates(corner_variant, direction_variant)

    shift_grid_to_align_light_1

    if @lights['2'].x == 29 && @lights['2'].y == 59 && @lights['3'].x == 56 && @lights['3'].y == 35
      p "#{@lights['2026'].x},#{@lights['2026'].y}"
      break
    end
  end
end
