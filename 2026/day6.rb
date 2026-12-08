lines = File.readlines("inputs/day6.txt", chomp: true)

# Construct the graph
$adj_list = Hash.new { |h, k| h[k] = Set.new() }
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

# NOTE: we force the first corner to be bottom left corner, and then others are determined dynamically
# NOTE: corners are always provided in the order: bottom left, bottom right, top left, top right
def construct_grid(corners, size, center)
    dr = [0, 1, 0, -1]
    dc = [1, 0, -1, 0]

    d_ind = 0
    r = 0
    c = 0
    node = corners[0]

    square_sizes = [0] + (1..size).step(2).to_a
    pp square_sizes
    layer = size.div(2) + 1
    elements_left_in_layer = (square_sizes[layer]**2 - square_sizes[layer-1]**2).to_i
    layer_elements = Array.new(size.div(2) + 3) { Set.new() }
    while layer > 0 
        neighbours = $adj_list[node].filter { |ele| not $grid_mapping.include?(ele) }
        neighbour_count = neighbours.map do |neighbour|
                [neighbour, $adj_list[neighbour].filter { |ele| not layer_elements[layer+1].include?(ele) }.length]
            end.sort_by { |ele| ele[1]}

        layer_elements[layer] << node # add current node to current ring
        
        elements_left_in_layer -= 1

        $grid_mapping[node] = [r, c]

        if node == center
            break
        end

        next_node = neighbour_count[0]
        if next_node[0] == center and neighbour_count.length > 1
            next_node = neighbour_count[1]
        end

        if elements_left_in_layer == 0
            d_ind += 1
            d_ind %= 4
        end
        
        r += dr[d_ind]
        c += dc[d_ind]

        if next_node[1] == 2 
            d_ind += 1
            d_ind %= 4
        end

        if elements_left_in_layer == 0
            layer -= 1
            elements_left_in_layer = (square_sizes[layer]**2 - square_sizes[layer-1]**2).to_i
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

    grid.each do |row|
        puts row.join(" ")
    end
    pp $grid_mapping["1"]
    pp $grid_mapping["2"]
    pp $grid_mapping["3"]
    pp $grid_mapping["2026"]
end

corners, size, center = part1()
puts center

part2(corners, size.to_i, center)

=begin
ICL, just used math afterwards to solve for transformation

we can use Affine transformation and solve the system of equations for the transformation matrix

Av + t => form of affine transformation
=end