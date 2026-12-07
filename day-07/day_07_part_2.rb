require 'z3'

class Location
  attr_reader :x, :y

  def initialize(id)
    @x = Z3.Int("#{id}x")
    @y = Z3.Int("#{id}y")
  end
end

def get_location(id)
  @locations[id] ||= Location.new(id)
end

def setup_multivariable_system(instructions, solver)
  instructions.each do |line|
    split_line = line.split
    location_id = split_line[0]
    location = get_location(location_id)

    if split_line[2] == 'at'
      coordinates = split_line[3].split(',').map(&:to_i)
      solver.assert location.x == coordinates[0]
      solver.assert location.y == coordinates[1]
    elsif split_line[3] == 'from'
      other_location = get_location(split_line[4])
      delta_x, delta_y = split_line[2].split(',').map(&:to_i)
      solver.assert other_location.x + delta_x == location.x
      solver.assert other_location.y + delta_y == location.y
    else # between
      end_point_a = get_location(split_line[3])
      end_point_b = get_location(split_line[5])
      solver.assert location.x * 2 == end_point_a.x + end_point_b.x
      solver.assert location.y * 2 == end_point_a.y + end_point_b.y
    end
  end
end

@locations = {}
instructions = File.readlines('day-07/input.txt').map(&:strip)

solver = Z3::Solver.new
setup_multivariable_system(instructions, solver)
p solver.check
p solver.model
