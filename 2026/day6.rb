lines = File.readlines("inputs/day6.txt", chomp: true)

# Construct the graph
$adj_list = Hash.new { |h, k| h[k] = [] }
lines.map do |line| 
    from, many_to = line.split("-")
    tos = many_to.split(",")

    tos.each do |to|
        $adj_list[from] << to
       $adj_list[to] << from
    end
end

def traverse_from_corner(corner, max_depth)
    seen = Set.new()
    q = [[corner, 0]]

    while not q.empty?
        # TODO: why tf does bfs fix this implementation????
        curr, depth = q.shift 

        next if seen.include?(curr) or depth > max_depth

        seen.add(curr)

        $adj_list[curr].map { |neighbour| q << [neighbour, depth + 1] }    
    end

    return seen
end

def part1()
    corners = $adj_list.each_key.filter { |k| $adj_list[k].length == 2 }
    size = ($adj_list.keys.length ** 0.5)

    units_to_center = size.div(2) * 2

    set1 = traverse_from_corner(corners[0], units_to_center)
    set2 = traverse_from_corner(corners[1], units_to_center)
    set3 = traverse_from_corner(corners[2], units_to_center)
    set4 = traverse_from_corner(corners[3], units_to_center)

    intersection = set1 & set2 & set3 & set4
    return [corners, size, intersection.first]
end

$grid_mapping = {}

def distance_to_corners(corners)
    seen = Set.new()
    q = [[corners[0], 0]]
    distance = [0, 0, 0, 0]

    while not q.empty?
        curr, depth = q.shift 

        next if seen.include?(curr)
        corners.each_with_index do |c, ind|
            if curr == c
                distance[ind] = depth
            end
        end

        seen.add(curr)

        $adj_list[curr].map { |neighbour| q << [neighbour, depth + 1] }    
    end

    return distance
end

def get_unmapped_neighbours(point)
    return $adj_list[point].map do |neighbour|
        next if $grid_mapping.include?(neighbour)

        neighbour
    end.compact
end

# NOTE: we force the first corner to be bottom left corner, and then others are determined dynamically
# NOTE: corners are always provided in the order: bottom left, bottom right, top left, top right
def construct_grid(corners, size, center)
    dr = [0, 1, 0, -1]
    dc = [1, 0, -1, 0]

    d_ind = 0
    r = 0
    c = 0
    node = corners[0]
    l = size 
    while node != center
        unmapped_neighbours = get_unmapped_neighbours(node)

        neighbour_count = unmapped_neighbours.map do |neighbour|
            [neighbour, get_unmapped_neighbours(neighbour).length]
        end.sort_by { |ele| ele[1]}
        # pp node
        if neighbour_count.length == 3
            pp neighbour_count
            pp neighbour_count.length
            pp node
            pp [r, c]
        end
        # pp neighbour_count
        # pp $grid_mapping.keys.length
        # pp [r, c]
        

        next_node = neighbour_count[0]
        # if next_node == nil
        #     break
        # end
        # pp next_node
        if next_node[0] == center and neighbour_count.length > 1
            next_node = neighbour_count[1]
        end

        $grid_mapping[node] = [r, c]

        r += dr[d_ind]
        c += dc[d_ind]

        if next_node[1] <= 2
            d_ind += 1
            d_ind %= 4
        end

        node = next_node[0]
    end
    
    $grid_mapping[node] = [r, c]
    grid = Array.new(size) { Array.new(size, "null") }
    $grid_mapping.each_key do |k|
        r, c = $grid_mapping[k]
        grid[r][c] = k 
    end

    grid
end

# PART 2, basically just need to reconstruct the grid from the known coordinates
def part2(corners, size, center)

    corner_distance = distance_to_corners(corners)
    corners_with_dist = corners.each_with_index.map do |c, ind|
        [c, corner_distance[ind]]
    end.sort_by { |tuple| tuple[1] }

    sorted_corners = corners_with_dist.map { |c, dist| c }

    grid = construct_grid(corners, size, center)
    # p $grid_mapping.keys.length
    # p $adj_list.keys.length
    grid.each do |row|
        puts row.join(" ")
    end
    pp $grid_mapping
    pp $grid_mapping.include?(center)
    return 1
end

corners, size, center = part1()
# p center

=begin
[["758", 3], ["1654", 3], ["445", 4]]
3
"15"
[10, 34]
[["1654", 2], ["746", 4], ["246", 4]]
3
"1542"
[14, 34]
[["746", 3], ["1232", 4], ["884", 4]]
3
"1274"
[15, 31]
=end

pp $adj_list["15"]
pp $adj_list["1542"]
pp $adj_list["1274"]

puts part2(corners, size, center)