require 'z3'

class Location
  attr_reader :x, :y

  def initialize(id)
    # Evidently although the entire problem statement only deals with integers,
    # some of the "between" instructions in the real input (but not the example
    # input) result in .5 values. Thus, need to use "Z3.Real" rather than "Z3.Int"
    # here. :-(
    @x = Z3.Real("#{id}x")
    @y = Z3.Real("#{id}y")
  end
end

def get_location(id)
  @locations[id] ||= Location.new(id)
end

def setup_multivariable_system(instructions, solver, related_ids)
  instructions.each do |line|
    split_line = line.split
    location_id = split_line[0]
    location = get_location(location_id)

    if split_line[2] == 'at'
      coordinates = split_line[3].split(',').map(&:to_i)
      solver.assert location.x == coordinates[0]
      solver.assert location.y == coordinates[1]
    elsif split_line[3] == 'from'
      next unless related_ids.include?(location_id) && related_ids.include?(split_line[4])

      other_location = get_location(split_line[4])
      delta_x, delta_y = split_line[2].split(',').map(&:to_i)
      solver.assert other_location.x + delta_x == location.x
      solver.assert other_location.y + delta_y == location.y
    else # between
      next unless related_ids.include?(location_id) && related_ids.include?(split_line[3]) && related_ids.include?(split_line[5])

      end_point_a = get_location(split_line[3])
      end_point_b = get_location(split_line[5])
      solver.assert location.x * 2 == end_point_a.x + end_point_b.x
      solver.assert location.y * 2 == end_point_a.y + end_point_b.y
    end
  end
end

# Return all ID values from the instruction lines that are (via any number of steps)
# related to "X".
# (At least the puzzle statement did drop a hint about "unrelated instructions".)
def ids_related_to_x(instructions)
  related_ids = Set.new(['X'])
  while true
    initial_size = related_ids.count
    instructions.each do |instruction|
      split_line = instruction.split
      line_locations = []
      line_locations << split_line[0]
      line_locations << split_line[4] if split_line[3] == 'from'
      if split_line[2] == 'between'
        line_locations << split_line[3]
        line_locations << split_line[5]
      end

      next unless line_locations.any? { |location| related_ids.include?(location) }

      related_ids.merge(line_locations)
    end

    break unless related_ids.count > initial_size
  end

  related_ids
end

@locations = {}
instructions = File.readlines('day-07/input.txt').map(&:strip)

related_ids = ids_related_to_x(instructions)

solver = Z3::Solver.new
setup_multivariable_system(instructions, solver, related_ids)

solver.check
location_x = get_location('X')
p "Location X: x=#{solver.model[location_x.x]}, y=#{solver.model[location_x.y]}"
