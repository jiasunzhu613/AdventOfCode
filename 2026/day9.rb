require_relative "utils/vector.rb"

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
    vecs = (0..1).each.map { |j| Vector.new($grid_drs[i][j], $grid_dcs[i][j])}.sort 
    $dir_vec_char_map[vecs] = i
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

                        in_edges[Vector.new(rr, cc)] << Vector.new(-dr[i], -dc[i])
                        in_edges_chars[Vector.new(rr, cc)] << char 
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

        discovered += 1
        grid[r][c] = $grid_chars[$dir_vec_char_map[sorted_key]]
    end

    discovered
end

def discover_all(grid)
    while discover_possible_partials(grid) != 0
        puts "next"
        # grid.each do |line|
        #     puts line
        # end
    end
end

def find_all_uncertain_sections(grid)
end

def guess_section(grid, section)
end

def guess(grid, sections)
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
