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
      # "rotation" here is the delta to be applied to x and/or y to compute each
      # corner of the rotated square.
      #
      # The possible values for "rotation" range from 0 (which is just the
      # original, unrotated square) to one less than the square side size.
      #.
      # A key to figuring out the math here was realizing that the side size
      # of the rotated square does NOT remain constant as we do our rotations --
      # it shrinks!
      (0..square_side_size - 1).each do |rotation|
        x0 = x + rotation
        y0 = y
        x1 = x + square_side_size
        y1 = y + rotation
        x2 = x + square_side_size - rotation
        y2 = y + square_side_size
        x3 = x
        y3 = y + square_side_size - rotation

        total_squares += 1 if tree_present_at(y0, x0) \
                              && tree_present_at(y1, x1) \
                              && tree_present_at(y2, x2) \
                              && tree_present_at(y3, x3)
      end
    end
  end
end

p total_squares
