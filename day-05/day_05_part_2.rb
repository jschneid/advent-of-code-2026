# Note: To get this to run on MacOS without it throwing a "stack level too deep
# (SystemStackError)", need to increase the default stingy stack limit via setting
# an environment variable, e.g.:
#
# RUBY_THREAD_VM_STACK_SIZE=4194304

def new_readout(button, initial_readout)
  updated_readout = if button.length == 3
                      (initial_readout.to_s + button[1]).to_i
                    elsif button[1] == '*'
                      initial_readout * button[2..-2].to_i
                    elsif button[1] == '/'
                      initial_readout / button[2..-2].to_i
                    elsif button[2] == '-'
                      initial_readout.to_s.tr(button[1], button[4]).to_i
                    elsif button[1] == 'o'
                      initial_readout.to_s(8).to_i
                    elsif button[1] == 'b'
                      initial_readout.to_s[0..-2].to_i
                    end

  return initial_readout if updated_readout > 9999

  updated_readout
end

def press_button(button, buttons, readout, button_presses, result_numbers)
  updated_readout = new_readout(button, readout)

  return if result_numbers.include?(updated_readout)

  result_numbers.add(updated_readout)

  buttons.each do |next_button|
    press_button(next_button, buttons, updated_readout, button_presses + 1, result_numbers)
  end
end

buttons = File.read('day-05/input.txt').split

result_numbers = Set[0]
buttons.each do |button|
  press_button(button, buttons, 0, 1, result_numbers)
end
p result_numbers.sum
