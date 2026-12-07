require 'chunky_png'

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
        if !reference_location.x.nil?
          set_relative_location(location, reference_location, split_line[2])
          unresolved_instructions -= [line]
        elsif !location.x.nil?
          set_inverse_relative_location(reference_location, location, split_line[2])
          unresolved_instructions -= [line]
        end
      elsif split_line[2] == 'between'
        reference_location_0 = get_location(split_line[3])
        reference_location_1 = get_location(split_line[5])
        if !reference_location_0.x.nil? && !reference_location_1.x.nil?
          set_location_between(location, reference_location_0, reference_location_1)
          unresolved_instructions -= [line]
        elsif !location.x.nil?
          if !reference_location_0.x.nil?
            set_extrapolated_location(reference_location_1, location, reference_location_0)
            unresolved_instructions -= [line]
          elsif !reference_location_1.x.nil?
            set_extrapolated_location(reference_location_0, location, reference_location_1)
            unresolved_instructions -= [line]
          end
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

def set_inverse_relative_location(location, reference_location, delta_string)
  delta_x, delta_y = delta_string.split(',')

  location.x = reference_location.x - delta_x.to_i
  location.y = reference_location.y - delta_y.to_i
end

def set_location_between(location, reference_location_0, reference_location_1)
  location.x = (reference_location_0.x + reference_location_1.x) / 2
  location.y = (reference_location_0.y + reference_location_1.y) / 2
end

def set_extrapolated_location(location, middle_location, end_location)
  delta_x = end_location.x - middle_location.x
  delta_y = end_location.y - middle_location.y
  location.x = middle_location.x - delta_x
  location.y = middle_location.y - delta_y
end

def delete_locationless_locations
  @locations.delete_if { |key, value| value.x.nil? }
end

def write_png
  min_x = @locations.values.map(&:x).min
  max_x = @locations.values.map(&:x).max
  min_y = @locations.values.map(&:y).min
  max_y = @locations.values.map(&:y).max

  png = ChunkyPNG::Image.new(max_x - min_x + 1, max_y - min_y + 1, ChunkyPNG::Color::BLACK)
  @locations.values.each do |location|
    png[location.x - min_x, location.y - min_y] = ChunkyPNG::Color.rgb(255, 200, 200)
  end
  png.save('day-07/day-07.png')
  p 'Wrote: day-07/day-07.png'
end

@locations = {}
instructions = File.readlines('day-07/input.txt').map(&:strip)
unresolved_instructions = initial_pass(instructions)
resolve_remaining(unresolved_instructions)
delete_locationless_locations

p "Identified #{@locations.length} locations"

write_png
