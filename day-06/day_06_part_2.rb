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

# def any_corner_light
#   @lights.values.find { |light| light.connections.count == 2 }
# end

def shift_to_align_light_1

end



def assign_top_row_x_y_coordinates(corner_variant, direction_variant)
  corner_light = @lights.values.select { |light| light.connections.count == 2 }[corner_variant]
  corner_light.x = 0
  corner_light.y = 0

  # p "Wiring up corner ID #{corner_light.id} at x=0, y=0 having #{corner_light.connections.count} connections"

  adjacent_top_row_light = corner_light.connections.select { |light| light.connections.count == 3 && light.x.nil? }[direction_variant]
  adjacent_top_row_light.x = 1
  adjacent_top_row_light.y = 0

  previous_light = adjacent_top_row_light
  x = 2
  while true
    adjacent_top_row_light = previous_light.connections.find { |light| light.connections.count == 3 && light.x.nil? }
    break if adjacent_top_row_light.nil?

    # p "Wiring up ID #{adjacent_top_row_light.id} at x=#{x}, y=0 having #{adjacent_top_row_light.connections.count} connections"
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

# remove_outer_lights while @lights.count > 1
# p @lights.keys[0]

(0..3).each do |corner_variant|
  (0..1).each do |direction_variant|
    assign_x_y_coordinates(corner_variant, direction_variant)

    p "1: x=#{@lights['1'].x} y=#{@lights['1'].y}"
    p "2: x=#{@lights['2'].x} y=#{@lights['2'].y}"
    p "3: x=#{@lights['3'].x} y=#{@lights['3'].y}"

  end
end


# top_row = @lights.values.select { |light| light.y == 1 }
# top_row.each do |light|
#   p "#{light.id}: #{light.connections.count}"
# end

#p corner_light.connections.to_a[0].id


#As-is:
# 36,27
# So if I shift this thing over x+11, y+3, then 1: 47,30

# Algorithm?
# Shift to line up light 1
# See if 2 and 3 are in position
# else rotate (up to 3 times)
# else revert to original, flip, check; else rotate up to 3 times



# Flip horiz (x):
# 4,27

# Flip vert (y):
# 36,13

# Oh ug. I had assumed that some corner light would be at 0,0 but that isn't the case.
# I guess I should start by finding an orientation where x1 - 17 = y1

# p "max x:"
# p @lights.values.map(&:x).max
# p "max y:"
# p @lights.values.map(&:y).max

# Plan
# - Assign each Light an x and y coordinate
# - Print the coordinates of lights 1 2 3
# - See if I can work out the math by hand to move those to where they should be
#