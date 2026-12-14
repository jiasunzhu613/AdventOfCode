lines = File.readlines("inputs/day8.txt", chomp: true)

$PART2_EXTRA = 100000000000000

seed = lines[0].split(": ")[1]
start = lines[1].split(": ")[1].to_i
length = lines[2].split(": ")[1].to_i

# I HATE RUBY END INCLUSIVE SLICING FRICKKKKKKK
def part1(seed, start, length)
    string = "."
    string << seed

    iteration = 1
    while string.length < start + length + 1
        puts string
        string << string[iteration..iteration+iteration-1].reverse!
        iteration += 1
    end

    # puts string
    string[start..start + length - 1]
end

def part2(seed, start, length)

end

puts part1(seed, start, length)