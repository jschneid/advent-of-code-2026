def find_cycle_lengths(barcode)
  # This solution might be a bit of a cheat? But it's fast!
  #
  # The solution value will is going to be the shortest cycle in the long input
  # string. Therefore, starting with each non-"?" character in the input, for various
  # values of N, repeatedly advance N characters through the barcode at a time
  # until we find a mismatch. When we do, we know that N isn't a valid cycle length.
  #
  # Keep eliminating more values of "N" until there's only one left. Then that's
  # our answer!
  #
  # Assumption: The solution cycle length will be between 10 and 2000 characters.
  possible_cycle_lengths = (10..2000).to_a
  non_wildcard_index = 0

  while possible_cycle_lengths.length > 1
    # Set non_wildcard_index to the next non-"?" character in the barcode.
    non_wildcard_index = barcode.index(/[^?]/, non_wildcard_index + 1)

    possible_cycle_lengths.clone.each do |cycle_length|
      # Advance through the barcode N (cycle_length) characters at a time until
      # we find a mismatch (a character other than "?" or the starting non-"?"
      # character). If/when we find a mismatch, remove the current cycle_length
      # from our set of possible solutions.
      i = non_wildcard_index + cycle_length
      while i < barcode.length
        if barcode[i] != '?' && barcode[i] != barcode[non_wildcard_index]
          possible_cycle_lengths -= [cycle_length]
          break
        end
        i += cycle_length
      end
    end
  end

  possible_cycle_lengths[0]
end

barcode = File.readlines('day-04/input.txt').map(&:strip).join
p find_cycle_lengths(barcode)
