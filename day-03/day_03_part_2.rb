def tree_present_at(y, x)
  return false if y >= @rows.length
  return false if x >= @rows[0].length

  @rows[y][x] == '#'
end

@rows = File.readlines('day-03/input.txt').map(&:strip)

max_square_side_size = [@rows[0].length, @rows.length].min - 1

total_squares = 0
(1..max_square_side_size).each do |square_side_size|
  (0..@rows.length - square_side_size - 1).each do |y|
    (0..@rows[0].length - square_side_size - 1).each do |x|

      total_squares += 1 if tree_present_at(y, x) \
                            && tree_present_at(y, x + square_side_size) \
                            && tree_present_at(y + square_side_size, x) \
                            && tree_present_at(y + square_side_size, x + square_side_size) \
    end
  end
end

p total_squares
