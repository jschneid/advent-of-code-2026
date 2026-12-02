PATH = 'roygbvroygbv'

def distance_to_next_waypoint(start_waypoint, end_waypoint)
  start_position = PATH.index(start_waypoint)
  end_position = PATH.index(end_waypoint, start_position + 1)
  end_position - start_position
end

program = File.read('day-02/input.txt').strip
index = 0
total_distance = distance_to_next_waypoint('r', program[index])
while index < program.length - 1
  total_distance += distance_to_next_waypoint(program[index], program[index + 1])
  index += 1
end

p total_distance
