class Light
  attr_reader :id
  attr_accessor :connections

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

def outer_lights
  @lights.values.select { |light| light.connections.count < 4 }
end

def remove_outer_lights
  outer_lights.each do |light|
    light.connections.each do |connected_light|
      connected_light.connections.delete(light)
    end
    @lights.delete(light.id)
  end
end

@lights = {}
instruction_manual_lines = File.readlines('day-06/input.txt').map(&:strip)
wire_up_lights(instruction_manual_lines)

remove_outer_lights while @lights.count > 1
p @lights.keys[0]
