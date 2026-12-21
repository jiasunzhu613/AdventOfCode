require_relative "utils/vector.rb"
require_relative "utils/dsu.rb"

grid = File.readlines("inputs/day9.txt", chomp: true)

$grid_chars = [".", "-", "|", "F", "7", "J", "L"]

$base_print_time = {
    "-" => 3, 
    "|" => 2, 
    "F" => 5,
    "7" => 7, 
    "J" => 13, 
    "L" => 11
}

$grid_drs = [
    [0, 0, 1, -1], # .
    [0, 0],        # -
    [1, -1],       # |
    [0, 1],        # F
    [0, 1],        # 7
    [0, -1],       # J
    [0, -1]        # L
]

$grid_dcs = [
    [1, -1, 0, 0], # .
    [1, -1],       # -
    [0, 0],        # |
    [1, 0],        # F
    [-1, 0],       # 7
    [-1, 0],       # J
    [1, 0]         # L
]

$dir_vec_char_map = {}
(1..$grid_drs.length - 1).each.map do |i|
    vecs = (0..1).each.map { |j| Utils::Vector.new($grid_drs[i][j], $grid_dcs[i][j])}.sort
    $dir_vec_char_map[vecs] = i
end

$dsu = Utils::DisjointSet.new()

for i in 0..grid.length-1
    for j in 0..grid[0].length-1
        $dsu.add(Utils::Vector.new(i, j))
    end
end

def discover_possible_partials(grid)
    n = grid.length
    m = grid[0].length
    in_edges = Hash.new{ |h, k| h[k] = [] }
    in_edges_chars = Hash.new{ |h, k| h[k] = [] }

    grid.each_with_index do |row, r|
        row.each_char.each_with_index do |char, c|
            $grid_chars.each_with_index do |gc, ind|
                if gc == char
                    dr = $grid_drs[ind]
                    dc = $grid_dcs[ind]
                    dlen = dr.length

                    for i in 0..dlen - 1
                        rr = r + dr[i]
                        cc = c + dc[i]

                        next if rr < 0 or rr >= n or cc < 0 or cc >= m

                        in_edges[Utils::Vector.new(rr, cc)] << Utils::Vector.new(-dr[i], -dc[i])
                        in_edges_chars[Utils::Vector.new(rr, cc)] << char
                    end
                    break # break out early 
                end
            end
        end
    end

    # in_edges = in_edges.filter { |k| in_edges[k].length == 2 }

    # Two ways we can have a resolvable tile
    # 1) only 2 in edges
    # 2) exactly 2 named tiles that we not broken
    
    discovered = 0

    # only 2 in edges case
    in_edges.each_key do |k|
        # p k.to_s
        # p in_edges[k]
        r, c = k
        char = grid[r][c]
        sorted_key = in_edges[k].sort
        
        next if char != "."
        next if $dir_vec_char_map[sorted_key] == nil

        sorted_key.each do |ddr, ddc|
            rr = r + ddr
            cc = c + ddc

            $dsu.unify(Utils::Vector.new(r, c), Utils::Vector.new(rr, cc))
        end

        discovered += 1
        grid[r][c] = $grid_chars[$dir_vec_char_map[sorted_key]]
    end

    # exactly 2 named tiles
    in_edges.each_key do |k|
        # p k.to_s
        # p in_edges[k]
        r, c = k
        char = grid[r][c]
        
        next if char != "."
        
        desired_indices = in_edges_chars[k].each_with_index.filter { |c, ind| $grid_chars[1..-1].include?(c) }
        next if desired_indices.length != 2

        sorted_key = desired_indices.map { |val, ind| in_edges[k][ind] }.sort
        sorted_key.each do |ddr, ddc|
            rr = r + ddr
            cc = c + ddc

            $dsu.unify(Utils::Vector.new(r, c), Utils::Vector.new(rr, cc))
        end

        discovered += 1
        grid[r][c] = $grid_chars[$dir_vec_char_map[sorted_key]]
    end

    # grid.each do |line|
    #     puts line
    # end
    # puts 
    discovered
end

def discover_all(grid)
    while discover_possible_partials(grid) != 0
        puts "next"
    end
end

def uncover_uncertain_sections(grid)
    uncovered = 0

    max_row = grid.length
    max_col = grid[0].length

    grid.each_with_index do |row, r|
        row.each_char.each_with_index do |char, c|
            next if char != "."

            dr = $grid_drs[0]
            dc = $grid_dcs[0]
            dlen = dr.length

            possible_vectors = []
            for i in 0..dlen - 1
                rr = r + dr[i]
                cc = c + dc[i]

                next if rr < 0 or rr >= max_row or cc < 0 or cc >= max_col

                points_to_char = false
                if grid[rr][cc] != "." and grid[rr][cc] != "#"
                    gc_ind = $grid_chars.index(grid[rr][cc])
                    vecs = (0..1).each.map { |j| Utils::Vector.new($grid_drs[gc_ind][j], $grid_dcs[gc_ind][j])}.sort
                    points_to_char = vecs.include?(Utils::Vector.new(dr[i] * -1, dc[i] * -1))
                end
                
                if $dsu.same_set?(Utils::Vector.new(r, c), Utils::Vector.new(rr, cc)) and points_to_char
                    possible_vectors << Utils::Vector.new(dr[i], dc[i])
                elsif not $dsu.same_set?(Utils::Vector.new(r, c), Utils::Vector.new(rr, cc)) and grid[rr][cc] == "." # make sure it is different set but also still a partially broken node
                    possible_vectors << Utils::Vector.new(dr[i], dc[i])
                end
            end

            next if possible_vectors.length != 2

            sorted_key = possible_vectors.sort
            sorted_key.each do |ddr, ddc|
                rr = r + ddr
                cc = c + ddc

                $dsu.unify(Utils::Vector.new(r, c), Utils::Vector.new(rr, cc))
            end
            grid[r][c] = $grid_chars[$dir_vec_char_map[sorted_key]]
            uncovered += 1
        end
    end

    # grid.each do |line|
    #     puts line
    # end
    # puts
    uncovered
end

def uncover_all(grid)
    while uncover_uncertain_sections(grid) != 0 or discover_possible_partials(grid) != 0
        puts "next uncover"
    end
end

def calculate_print_time(grid)
    time = 0

    grid.each_with_index do |row, r|
        row.each_char.each_with_index do |char, c|
            next if not $base_print_time.include?(char)

            time += $base_print_time[char] * (1 + r + c*1000)
        end
    end

    time
end

discover_all(grid)
grid.each do |line|
    puts line
end

puts calculate_print_time(grid)

uncover_all(grid)
grid.each do |line|
    puts line
end

# Main idea of part 2:
# Due to the condition of part 2 requiring one complete circuit
# We cannot connect two partially broken nodes in the same disjoint set
# This is because connecting nodes in the same disjoint set will lead to a cycle, which will cause the circuit to be composed of at least 2 loops
puts calculate_print_time(grid)

