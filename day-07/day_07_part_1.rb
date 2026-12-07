class Location
  attr_reader :id
  attr_accessor :x, :y

  def initialize(id)
    @id = id
  end
end

def get_location(id)
  @locations[id] ||= Location.new(id)
end

def initial_pass(instructions)
  unresolved_instructions = []
  instructions.each do |line|
    split_line = line.split
    if split_line[2] == 'at'
      location = get_location(split_line[0])
      coordinates = split_line[3].split(',').map(&:to_i)
      location.x = coordinates[0]
      location.y = coordinates[1]
    else
      unresolved_instructions << line
    end
  end
  unresolved_instructions
end

def resolve_remaining(unresolved_instructions)
  while true
    initial_length = unresolved_instructions.length
    unresolved_instructions.clone.each do |line|
      split_line = line.split
      location = get_location(split_line[0])
      if split_line[3] == 'from'
        reference_location = get_location(split_line[4])
        unless reference_location.x.nil?
          set_relative_location(location, reference_location, split_line[2])
          unresolved_instructions -= [line]
        end
      elsif split_line[2] == 'between'
        reference_location_0 = get_location(split_line[3])
        reference_location_1 = get_location(split_line[5])
        unless reference_location_0.x.nil? || reference_location_1.x.nil?
          set_location_between(location, reference_location_0, reference_location_1)
          unresolved_instructions -= [line]
        end
      end
    end
    break if unresolved_instructions.length == initial_length
  end
end

def set_relative_location(location, reference_location, delta_string)
  delta_x, delta_y = delta_string.split(',')

  location.x = reference_location.x + delta_x.to_i
  location.y = reference_location.y + delta_y.to_i
end

def set_location_between(location, reference_location_0, reference_location_1)
  location.x = (reference_location_0.x + reference_location_1.x) / 2
  location.y = (reference_location_0.y + reference_location_1.y) / 2
end

@locations = {}
instructions = File.readlines('day-07/input.txt').map(&:strip)
unresolved_instructions = initial_pass(instructions)
resolve_remaining(unresolved_instructions)
p "#{@locations['SHOVEL'].x},#{@locations['SHOVEL'].y}"
