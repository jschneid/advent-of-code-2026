parameters = File.readlines('day-08/input.txt')
seed = parameters[0][6..].strip
password_start = parameters[1][16..].to_i + 100000000000000
password_length = parameters[2][17..].to_i

# Let's see if we can find patterns in any particular letter > nope
# index of each 'a'
# as = (0 ... seed.length).find_all { |i| seed[i,1] == 'a' }
# p as

# Can I come up with a math equation that gives the nth character?
# (Without actually building out the string to length N?)

# N at char 0-4 is --
# N at char 5 is 1
# N at char 6-7 is 2
# N at char 8,9,10 is 3
# So I can find N for any i easily enough.

# times each character is used, starting with the first "a":
# 1,1,2,2,3,3,4,4,5,5,
# a,b,c,d,e,a,c,b,e,d,

# steps (N) at which each character is read:
# index 1 (a): N=1
# 2 (b): 2
# 3 (c): 2,3
# 4 (d): 3,4
# 5 (e): 3,4,5
# 6 (a): 4,5,6
# 7 (c): 4,5,6,7
# 8 (b): 5,6,7,8
# 9 (e): 5,6,7,8,9
#10 (d): 6,7,8,9,10
#11 (c): 6,7,8,9,10,11
# it looks easy to derive those N values from the index!
# the step # == max N (!)
# the step # / 2 + 1 == min N

def first_step_that_reads_index(index)
  index / 2 + 1
end

def last_step_that_reads_index(index)
  index # the step is equal to the index, e.g. char at index 11 is last read in step 11
end

p "Seed=#{seed}"

def password_letter_at(index, seed)
  # p "Index: #{index}"
  while index > seed.length - 1
    set_number = find_set_number_exact(index, seed)
    # p "Set number: #{set_number}"


    set_number_max_index = max_index_for_set_number(set_number, seed)
    # p "Index of end of that set: #{set_number_max_index}"
    delta = set_number_max_index - index
    # p "Delta between end of set and index: #{delta}"




    index_char_was_read_from = set_number + delta - 1
    # p "index_char_was_read_from: #{index_char_was_read_from}"

    index = index_char_was_read_from

  end
  p "char at index=#{seed[index]}"
  seed[index]
end

# SOLVED
# indexes into which characters are written (after initial seed), for step N:
# N=1: 1 (a)
# 2: 2.3 (c,b)
# 3: 4,5,6 (e,d,c)
# 4: 7,8,9,10 (d,e,a,c)
# 5: 11,12,13,14,15 (ebcae)
# 6: 16,17,18,19,20,21
# 7: 22,23,24,25,26,27,28
# 8: 29,30,31,32,33,34,35,36
# 9: 37,38,39,40,41,42,43,44,45
# 10:46,47,48,49,50,51,52,53,54,55
# 11:56,57,58,59,60,61,62,63,64,65,66
# sequence length == N
# sequence max == 1+2+3+...+N
# sequence_min == 1+2+3+...+(N-1)+1

# So can I answer: For character at index 100000000000060, what step
# N was that character written in?
# Can I just brute force that answer? > no

# Given character index, find step N at which that character was written
def find_set_number_exact(index, seed)
  (1 + Integer.sqrt(8 * (index - seed.length + 1) - 7)) / 2
end

# for writes
def max_index_for_set_number(n, seed)
  n * (n + 1) / 2 + seed.length - 1
end

# for writes
def min_index_for_set_number(n, seed)
  n * (n + 1) / 2 - n + 1 + seed.length - 1
end

# p min_index_for_set_number(11, seed)
# p max_index_for_set_number(11, seed)

# d at 59 ("60th letter" in 0-based indexing)
# c at 60
# e at 61

#SOLUTION
password = ''
index = password_start - 1
while index < password_start - 1 + password_length
  password += password_letter_at(index, seed)
  index += 1
end
p password

# password_letter_at(62, seed)

# n = find_set_number_exact(71, seed)
# p "N: #{n}"

# sequence = (n_sequence_min(n)..n_sequence_max(n).to_s
# sequence_password_start_index = password_start - n_sequence_min


# Find the characters that were written in step N?