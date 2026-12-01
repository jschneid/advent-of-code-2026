container_id_frequencies = Hash.new(0)

File.foreach('day-01/input.txt') do |line|
  container_id_frequencies[line] += 1
end

sorted_frequencies = container_id_frequencies.sort_by { |id, quantity| quantity }

p 'Product of three most common IDs:'
p sorted_frequencies[-1][0].to_i * sorted_frequencies[-2][0].to_i * sorted_frequencies[-3][0].to_i

p 'Product of three least common IDs:'
p sorted_frequencies[0][0].to_i * sorted_frequencies[1][0].to_i * sorted_frequencies[2][0].to_i
