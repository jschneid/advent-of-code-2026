parameters = File.readlines('day-08/input.txt')
seed = parameters[0][6..].strip
password_start = parameters[1][16..].to_i
password_length = parameters[2][17..].to_i

n = 0
while seed.length < password_start - 1 + password_length
  seed += seed[n, n + 1].reverse
  n += 1
end

p seed[password_start - 1, password_length]
