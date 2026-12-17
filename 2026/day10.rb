require_relative "utils/vector.rb"

unsplitted_regions = File.read("inputs/day10.txt").split("\n\n")

regions = unsplitted_regions.map { |region| region.split("\n") }

# Part 1 procedure:
# For each robot, iteratively find the closest shelter location

def find_first_allowed_shelter(start, region, allowed_shelters)
    max_row = region.length
    max_col = region[0].length
    dr = [0, 0, -1, 1]
    dc = [1, -1, 0, 0]

    queue = [[start, 0]]
    visited = Set.new()

    while not queue.empty?
        vec, moves = queue.shift 
        r, c = vec

        next if visited.include?(vec)

        if region[r][c] == "S" and allowed_shelters.include?(vec)
            allowed_shelters.delete(vec)
            return [vec, moves]
        end

        visited << vec

        for i in 0..3
            rr = r + dr[i]
            cc = c + dc[i]

            next if region[rr][cc] == "#" or rr < 0 or cc < 0 or rr >= max_row or cc >= max_col

            queue << [Vector.new(rr, cc), moves + 1]
        end
    end

    pp start
    pp region
    puts "should not get here"
    [nil, nil] # could not find shelter
end

def find_all_in_region(symbol, region)
    loc = []
    
    region.each_with_index do |row, r|
        row.each_char.each_with_index do |char, c|
            next if char != symbol

            loc << Vector.new(r, c)
        end
    end 

    loc
end

def find_min_moves(region)
    all_robots = find_all_in_region("@", region)
    all_shelters = find_all_in_region("S", region)

    min_moves = 0
    all_robots.each do |robot|
        _, moves = find_first_allowed_shelter(robot, region, all_shelters)

        min_moves += moves
    end

    min_moves 
end

def part1(regions)
    regions.map do |region|
        # pp region # note: cant have this as last statement since it will be returned to the map!
        find_min_moves(region)
    end.reduce(:*)
end

puts part1(regions)