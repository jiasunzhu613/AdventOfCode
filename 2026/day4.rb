=begin
Brainstorming:
- we at least >= 1 letter for all cases
- maybe some sort of rotation thing with letter and placeholders

Note that we only need to give the number of letters needed not to reconstruct a sequence of possible letters

How to even know how many letters to use for only actual letters (no placeholders)?
 
For each length up to n, we check if that length is a valid repetition by checking if there could be a possible sequence
We do this by checking possible characters at each position if the sequence was of length k
=end

lines_pt1 = File.readlines("inputs/day4.txt", chomp: true)
lines_pt2 = [File.read("inputs/day4.txt", chomp: true).gsub(/\s/, "")]


def find_min_size(line, n)
    for l in 1..n do
        # For each length iterate over the line and add the characters to an array of possible at that index
        # and then we check that array of possible characters to see if there are any contradictions
        index_map = Hash.new { |h, k| h[k] = [] }
        line.each_char.each_with_index do |char, ind| 
            index_map[ind % l] << char
        end

        valid = index_map.each_key.map do |key|
            Set.new(index_map[key].filter{ |val| val != "?" }).length
        end.all? { |val| val <= 1 }

        if valid
            return l
        end
    end

    return n + 1
end

def solve(lines)
    counter = 0
    lines.each do |line|
        n = line.length - 1
        counter += find_min_size(line, n)
    end

    counter
end 

puts solve(lines_pt1)
puts solve(lines_pt2)
