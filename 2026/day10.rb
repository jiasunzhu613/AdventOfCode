require_relative "utils/vector.rb"
require_relative "utils/heap.rb"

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

            queue << [Utils::Vector.new(rr, cc), moves + 1]
        end
    end

    puts "should not get here"
    [nil, nil] # could not find shelter
end

def find_all_in_region(symbol, region)
    loc = []
    
    region.each_with_index do |row, r|
        row.each_char.each_with_index do |char, c|
            next if char != symbol

            loc << Utils::Vector.new(r, c)
        end
    end 

    loc
end

def find_min_moves(region)
    all_robots = find_all_in_region("@", region)
    all_shelters = find_all_in_region("S", region)

    region_robo_shelter_map = {}

    min_moves = 0
    all_robots.each do |robot|
        shelter, moves = find_first_allowed_shelter(robot, region, all_shelters)

        # map robot to its shelter location
        # this will be used later in part 2 to determine heuristic for A* algorithm
        region_robo_shelter_map[robot] = shelter

        min_moves += moves
    end

    [min_moves, region_robo_shelter_map]
end

def part1(regions)
    regions_robo_shelter_maps = []
    total = regions.map do |region|
        # pp region # note: cant have this as last statement since it will be returned to the map!
        min_moves, region_robo_shelter_map = find_min_moves(region)
        regions_robo_shelter_maps << region_robo_shelter_map

        min_moves
    end.reduce(:*) # Note on :* syntax => this is just referring to the multiply operator or function! function pointer essentially

    [total, regions_robo_shelter_maps]
end

def calculate_distance(all_robots, all_shelters)
    all_robots.each_with_index.map do |robot, ind|
        Utils::Vector.manhatten_distance(robot, all_shelters[ind])
    end.max
end

def calculate_valid_coordinates(new, old, max_row, max_col, region)
    rr, cc = new

    return old if rr < 0 or cc < 0 or rr >= max_row or cc >= max_col or region[rr][cc] == "#"

    new
end

def find_broadcasted_min_moves(region, region_robo_shelter_map)
    all_robots = find_all_in_region("@", region)
    all_shelters = find_all_in_region("S", region)

    max_row = region.length
    max_col = region[0].length
    dr = [0, 0, -1, 1]
    dc = [1, -1, 0, 0]

    # A* implementation as per https://en.wikipedia.org/wiki/A*_search_algorithm
    # A* is almost the same as Dijkstra's, except we maintain an additional parameter that represents estimated cost to target (in this case we used the max of the manhatten distances)
    # We still track the best # of moves to get to each location
    # But we order the priority queue by a sum of the current distance traveled (defined g_score(n) for node n) and estimated cost to target (defined h(n) for node n)
    start_dist = calculate_distance(all_robots, all_shelters)
    queue = Utils::Heap.new([[start_dist, all_robots, 0]], key: ->(x) { x[0] + x[2] }, type: Utils::Heap.min) # our key acts as calculating h(n) + g_score(n)
    g_score = Hash.new { |h, k| h[k] = Float::INFINITY }

    while not queue.empty?
        dist, robots, moves = queue.pop

        return moves if dist == 0

        for i in 0..3
            new_robots = robots.map do |robot|
                r, c = robot
                rr = r + dr[i]
                cc = c + dc[i]


                calculate_valid_coordinates(Utils::Vector.new(rr, cc), robot, max_row, max_col, region)
            end
            
            new_dist = calculate_distance(new_robots, all_shelters)

            if moves + 1 < g_score[new_robots]
                queue.push([new_dist, new_robots, moves + 1])
                g_score[new_robots] = moves + 1
            end
        end
    end

    nil
end

def part2(regions, regions_robo_shelter_maps)
    total = regions.each_with_index.map do |region, ind|
        min_moves = find_broadcasted_min_moves(region, regions_robo_shelter_maps[ind])
        p min_moves 

        min_moves
    end.reduce(:*)
end

total, regions_robo_shelter_maps = part1(regions)
puts total

total_part2 = part2(regions, regions_robo_shelter_maps)
puts total_part2

