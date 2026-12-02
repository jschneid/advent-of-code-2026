PATH = 'roygbvroygbv'

def distance_to_next_waypoint(start_waypoint, end_waypoint)
  start_position = PATH.index(start_waypoint)
  end_position = PATH.index(end_waypoint, start_position + 1)
  end_position - start_position
end

def read_program_color_counts
  program = File.read('day-02/input.txt').strip
  index = 0
  program_color_counts = Hash.new(0)
  while index < program.length
    program_color_counts[program[index]] += 1
    index += 1
  end
  program_color_counts
end

program_color_counts = read_program_color_counts
travel_plan = 'rvbgyo'
plan_index = 0
total_distance = 0
previous_color = 'r'

while plan_index <= travel_plan.length
  destination_color = travel_plan[plan_index]
  if program_color_counts[destination_color] > 0
    total_distance += distance_to_next_waypoint(previous_color, destination_color)
    total_distance += (program_color_counts[destination_color] - 1) * 6
    previous_color = destination_color
  end
  plan_index += 1
end

p total_distance