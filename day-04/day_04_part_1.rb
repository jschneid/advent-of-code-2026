def pattern_matches_barcode?(pattern, barcode)
  (0..barcode.length - 1).each do |i|
    current_pattern_character = pattern[i % pattern.length]
    return false unless barcode[i] == '?' || barcode[i] == current_pattern_character
  end
  true
end

def pattern_character_appears_too_often?(barcode_character_counts, pattern)
  pattern_character_counts = pattern.chars.tally
  pattern_character_counts.keys.each do |key|
    return false if pattern_character_counts[key] > barcode_character_counts[key] + (barcode_character_counts['?'] || 0)
  end
  true
end

def pattern_missing_needed_character?(barcode, pattern)
  barcode_uniq_chars = barcode.chars.uniq - ['?']
  barcode_uniq_chars.each do |char|
    return false unless pattern.include?(char)
  end
  true
end

def possible_patterns_of_length(barcode, pattern_length)
  barcode_unique_chars = barcode.delete('?').chars.uniq
  barcode_character_counts = barcode.chars.tally

  patterns = barcode.chars.permutation(pattern_length).map(&:join).uniq

  patterns.clone.each do |pattern|
    unless pattern.include?('?')
      patterns.delete(pattern) unless pattern_character_appears_too_often?(barcode_character_counts, pattern) && pattern_missing_needed_character?(barcode, pattern)
    end
  end

  # Go through each pattern in the list, and for the ones with one or more "?" wildcards,
  # delete that pattern from the list, replacing it a new entry for each possible
  # character that the wildcard could represent.
  pattern_index = 0
  while pattern_index < patterns.length
    pattern = patterns[pattern_index]

    unless pattern.include?('?')
      pattern_index += 1
      next
    end

    (0..pattern.length - 1).each do |i|
      next unless pattern[i] == '?'

      barcode_unique_chars.each do |char|
        new_pattern = pattern.sub('?', char)

        # Do a couple of preliminary checks on this potential new pattern.
        # Skip adding the new pattern if either check fails.
        unless new_pattern.include?('?')
          next unless pattern_character_appears_too_often?(barcode_character_counts, new_pattern)
          next unless pattern_missing_needed_character?(barcode, new_pattern)
        end

        patterns << new_pattern unless patterns.include?(new_pattern)
      end

      patterns.delete(pattern)
    end
  end

  patterns
end

def minimum_instructions_for_barcode(barcode)
  # Let's do some short-circuiting that we might not end up needing; but might also
  # end up saving some processing time.

  # All "?", or all "?" except one. In both cases, the repeating pattern is just
  # length 1: Whatever the one non-"?" character is, repeating; or in the case of
  # an all-"?" barcode, any character repeated.
  return 1 if barcode.count('?') >= barcode.length - 1

  # If the string is all one non-"?" character, then again the answer is 1.
  barcode_character_counts = barcode.chars.tally
  return 1 if barcode_character_counts.key?('?') && barcode_character_counts.keys.length == 2
  return 1 if barcode_character_counts.keys.length == 1

  (2..(barcode.length - 1)).each do |pattern_length|
    possible_patterns = possible_patterns_of_length(barcode, pattern_length)
    possible_patterns.each do |pattern|
      return pattern_length if pattern_matches_barcode?(pattern, barcode)
    end
  end

  barcode.length
end

barcodes = File.readlines('day-04/input.txt').map(&:strip)

total_instructions = 0
barcodes.each_with_index do |barcode, i|
  p "#{i}. #{barcode}"
  total_instructions += minimum_instructions_for_barcode(barcode)
end
p total_instructions
