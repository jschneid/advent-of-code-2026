container_id_frequencies = Hash.new(0)

File.foreach('day-01/input.txt') do |line|
  container_id_frequencies[line.to_i] += 1
end

sorted_frequencies = container_id_frequencies.sort_by { |id, quantity| quantity }

p 'Product of three most common IDs:'
p sorted_frequencies[-1][0] * sorted_frequencies[-2][0] * sorted_frequencies[-3][0]

p 'Product of three least common IDs:'
p sorted_frequencies[0][0] * sorted_frequencies[1][0] * sorted_frequencies[2][0]
