def trace_print_time(trace)
  case trace
  when '|'
    2
  when '-'
    3
  when 'F'
    5
  when '7'
    7
  when 'L'
    11
  when 'J'
    13
  else
    0
  end
end

def print_time(board)
  total_print_time = 0
  (0...board.count).each do |y|
    (0...board[0].length).each do |x|
      total_print_time += trace_print_time(board[y][x]) * (1 + y + (1000 * x))
    end
  end
  total_print_time
end

def trace_at(y, x, board)
  return '#' if y < 0 || x < 0 || y >= board.count || x >= board[0].length

  board[y][x]
end

def total_damaged_traces(board)
  board.map { |line| line.count('.') }.sum
end

def connects_down?(trace)
  ['F', '7', '|'].include?(trace)
end

def obstructs_down?(trace)
  ['#', 'L', 'J', '-'].include?(trace)
end

def connects_up?(trace)
  ['L', 'J', '|'].include?(trace)
end

def obstructs_up?(trace)
  ['#', 'F', '7', '-'].include?(trace)
end

def connects_right?(trace)
  ['F', 'L', '-'].include?(trace)
end

def obstructs_right?(trace)
  ['#', '7', 'J', '|'].include?(trace)
end

def connects_left?(trace)
  ['7', 'J', '-'].include?(trace)
end

def obstructs_left?(trace)
  ['#', 'F', 'L', '|'].include?(trace)
end

def deduce_trace(y, x, board)
  if obstructs_down?(trace_at(y - 1, x, board)) && obstructs_right?(trace_at(y, x - 1, board))
    board[y][x] = 'F'
  elsif obstructs_down?(trace_at(y - 1, x, board)) && obstructs_left?(trace_at(y, x + 1, board))
    board[y][x] = '7'
  elsif obstructs_up?(trace_at(y + 1, x, board)) && obstructs_right?(trace_at(y, x - 1, board))
    board[y][x] = 'L'
  elsif obstructs_up?(trace_at(y + 1, x, board)) && obstructs_left?(trace_at(y, x + 1, board))
    board[y][x] = 'J'
  elsif obstructs_down?(trace_at(y - 1, x, board)) && obstructs_up?(trace_at(y + 1, x, board))
    board[y][x] = '-'
  elsif obstructs_right?(trace_at(y, x - 1, board)) && obstructs_left?(trace_at(y, x + 1, board))
    board[y][x] = '|'
  elsif connects_down?(trace_at(y - 1, x, board)) && connects_right?(trace_at(y, x - 1, board))
    board[y][x] = 'J'
  elsif connects_down?(trace_at(y - 1, x, board)) && connects_left?(trace_at(y, x + 1, board))
    board[y][x] = 'L'
  elsif connects_up?(trace_at(y + 1, x, board)) && connects_right?(trace_at(y, x - 1, board))
    board[y][x] = '7'
  elsif connects_up?(trace_at(y + 1, x, board)) && connects_left?(trace_at(y, x + 1, board))
    board[y][x] = 'F'
  elsif connects_down?(trace_at(y - 1, x, board)) && connects_up?(trace_at(y + 1, x, board))
    board[y][x] = '|'
  elsif connects_right?(trace_at(y, x - 1, board)) && connects_left?(trace_at(y, x + 1, board))
    board[y][x] = '-'
  end
end

def deduce_traces(board)
  while true
    initial_damaged_traces = total_damaged_traces(board)

    (0...board.count).each do |y|
      (0...board[0].length).each do |x|
        deduce_trace(y, x, board) if board[y][x] == '.'
      end
    end

    damaged_traces = total_damaged_traces(board)
    break if damaged_traces == initial_damaged_traces
  end
end

board = File.readlines('day-09/input.txt').map(&:strip)
deduce_traces(board)
p print_time(board)