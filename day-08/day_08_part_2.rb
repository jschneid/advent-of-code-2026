parameters = File.readlines('day-08/input.txt')
seed = parameters[0][6..].strip
password_start = parameters[1][16..].to_i + 100000000000000
password_length = parameters[2][17..].to_i

# Given a character index, return the step N at which that character was written.
def find_step_number_of_index(index, seed)
  (1 + Integer.sqrt(8 * (index - seed.length + 1) - 7)) / 2
end

# Given a step number, return the index of the LAST character which that step
# writes in the password string.
def max_index_for_step_number(step, seed)
  step * (step + 1) / 2 + seed.length - 1
end

# Calculate the password letter that appears at the given index (without taking the
# time or memory to actually build out the password string to that point.)
#
# This works by, for the specified index and seed:
# 1. Do (constant-time) math to calculate the step number which writes that index.
# (Can be calculated because the number of characters written out by each successive
# step just increases by 1 each time -- matching the 1-based step number itself.)
#
# 2. Calculate the index of the LAST character that was WRITTEN by that step number.
#
# 3. Subtract to get the delta between the given index, and that last character.
# (Will be 0 if the given index IS the last character written in the step.)
#
# 4. Whatever the actual password character is at the given index will be equal to the
# character as the position from which the character was READ. We can see from the
# example on the problem page that the index of FIRST character READ in each step is
# equal to the step number itself (in 1-based indexing)! So the index of that character
# is the step number plus the delta from the previous step (because each step's string
# is read forwards but then written backwards). And again, we know those two characters
# are equal.
#
# 5. Repeat the above until our index value is in the range of the initial seed string.
# At that point, we can just read the character at that index!
#
# Since the index value is drastically reduced on every iteration, this runs very quickly,
# even for extremely large initial index values.
def password_letter_at(index, seed)
  while index > seed.length - 1
    step_number = find_step_number_of_index(index, seed)

    step_number_max_index = max_index_for_step_number(step_number, seed)
    delta = step_number_max_index - index

    index = step_number + delta - 1
  end
  seed[index]
end

password = ''
index = password_start - 1
while index < password_start - 1 + password_length
  password += password_letter_at(index, seed)
  index += 1
end
p password
