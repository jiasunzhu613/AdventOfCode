require_relative "utils/vector.rb"

# Idea: walking the traversal tree
# - Starting at SHOVEL, we can find its location by walking down its nodes
# - all nodes with actual coordinates are like leaves in the tree
$landmark_mapping = Hash.new { |h, k| h[k] = []}
$reverse_landmark_mapping = Hash.new { |h, k| h[k] = []}
$reverse_landmark_adj_list = Hash.new { |h, k| h[k] = []}
$global_memo_table = {}

# Abstract class
class Op
    def resolve
        raise NotImplementedError, "#{self.class} must implement #resolve"
    end

    def construct 
        raise NotImplementedError, "#{self.class} must implement #construct"
    end
end

class At < Op
    attr_reader :name, :x, :y
    def initialize(name, x, y)
        @name = name
        @x = x.to_i
        @y = y.to_i
    end

    def resolve
        if $global_memo_table.include?(name)
            $global_memo_table[name]
        end

        $global_memo_table[name] = Vector.new(x, y)
        # puts "AT #{$global_memo_table[self].x}, #{$global_memo_table[self].y}"
        $global_memo_table[name]
    end

    def construct 
        if $global_memo_table.include?(name)
            $global_memo_table[name]
        end

        $global_memo_table[name] = Vector.new(x, y)
        # puts "AT #{$global_memo_table[self].x}, #{$global_memo_table[self].y}"
        $global_memo_table[name]
    end
end

# Need to be able to construct from between as well
class Between < Op 
    attr_reader :name, :s1, :s2
    def initialize(name, s1, s2)
        @name = name
        @s1 = s1
        @s2 = s2
    end

    def resolve
        if $global_memo_table.include?(name)
            $global_memo_table[name]
        end

        p1 = extract(resolve_all($landmark_mapping[s1]))
        p2 = extract(resolve_all($landmark_mapping[s2]))

        $global_memo_table[name] = Vector.midpoint(p1, p2)
        # puts "BETWEEN #{$global_memo_table[self].x}, #{$global_memo_table[self].y}"
        $global_memo_table[name]
    end
end

class From < Op
    attr_reader :name, :x, :y, :s1 
    def initialize(name, x, y, s1)
        @name = name
        @x = x.to_i
        @y = y.to_i
        @s1 = s1
    end

    def resolve
        if $global_memo_table.include?(name)
            $global_memo_table[name]
        end

        # puts "ENTERED FROM FOR #{name} #{s1}"
        p1 = extract(resolve_all($landmark_mapping[s1]))
        # puts "GOT P1 FROM FOR #{name}"

        $global_memo_table[name] = p1 + Vector.new(x, y)
        # puts "FROM #{$global_memo_table[self].x}, #{$global_memo_table[self].y}"
        $global_memo_table[name]
    end

    def construct 
        p1 = $global_memo_table[s1]
        if p1 == nil
            return nil
        end

        $global_memo_table[name] = p1 + Vector.new(x, y)
        $global_memo_table[name]
    end
end

# This is used for between construction
# Essentially betweens can be reduced to an operation of FROM
# DistanceOf center and side node from center
class DistanceOfFrom < Op
    attr_reader :name, :s1, :s2 
    def initialize(name, s1, s2)
        @s1 = s1
        @s2 = s2
    end

    # NOTE when initing: s2 should be the center value
    def construct
        p1 = extract(resolve_all($landmark_mapping[s1]))
        p2 = extract(resolve_all($landmark_mapping[s2]))

        if p1 == nil or p2 == nil
            return nil
        end

        distance = p2 - p1
        $global_memo_table[name] = p2 + distance # LOWKEY not sure if this is p2 - p1 or the other way
        # puts "FROM #{$global_memo_table[self].x}, #{$global_memo_table[self].y}"
        $global_memo_table[name]
    end
end

def resolve_all(arr)
    res = arr.map do |ele|
        ele.resolve()
    end

    raise "all resolutions failed" if res.all?(&:nil?)
    res
end

def extract(res)
    set_res = Set.new(res.compact)

    raise "contradiction, more than one possible resolution, there is superposition???" if set_res.length > 1

    set_res.first
end

# Every FROM statement can be inverted by inverting the sign of the coordinates
# Every Between statement can be 

lines = File.readlines("inputs/day7.txt", chomp: true)

patterns = [
    /(.*) is at ([-+]?\d+),([-+]?\d+)/,
    /(.*) is between (.*) and (.*)/,
    /(.*) is ([-+]?\d+),([-+]?\d+) from (.*)/
]

class_mapping = [At, Between, From]
leaf_nodes = [] # We want to use leaf nodes to recursively build the tree upward

lines.each do |line|
    patterns.each_with_index do |pattern, ind|
        match = line.match(pattern)
        if match = line.match(pattern) 
            key = match[1]
            val = class_mapping[ind].new(key, *match[2..-1])
            # if $landmark_mapping.include?(key)
            #     puts "#{key} already mapped somehow (most likely due to reverse mapping)"
            # end
            $landmark_mapping[key] << val

            if ind == 0
                $reverse_landmark_mapping[key] << val
                leaf_nodes << key
            elsif ind == 1
                # need to build two distanceOfFrom instances
                # left_key = match[2]
                # left_args = [match[3], match[1]]
                # left_val = DistanceOfFrom.new(left_key, *left_args)
                # $reverse_landmark_mapping[left_key] << left_val
                # $reverse_landmark_adj_list[key] << left_key

                # right_key = match[3]
                # right_args = [match[2], match[1]]
                # right_val = DistanceOfFrom.new(right_key, *right_args)
                # $reverse_landmark_mapping[right_key] << right_val
                # $reverse_landmark_adj_list[key] << right_key
            elsif ind == 2
                # A is x,y from B
                # If we have B, we can resolve A from B
                # If we have A instead, we can construct B from A
                # add reverse edge for all from statements
                key2 = match[-1]
                args = [key2, (match[2].to_i * -1).to_s, (match[3].to_i * -1).to_s, match[1]]
                val2 = class_mapping[ind].new(*args)
                $reverse_landmark_mapping[key2] << val2 # how tf do you process this then...
                $reverse_landmark_adj_list[key] << key2
            end

            break
        end
    end
end

# pp $reverse_landmark_mapping
def reverse_construct(leaf_nodes, filter_class)
    # maybe do reverse construct breath wise???
    q = leaf_nodes.dup
    seen = Set.new()
    new_leaves = leaf_nodes

    while not q.empty?
        curr = q.shift
        
        ops_to_process = $reverse_landmark_mapping[curr].each.filter {|ele| ele.is_a?(filter_class) or ele.is_a?(At)}
        next if ops_to_process.empty?

        next if seen.include?(curr)

        seen.add(curr)

        results = ops_to_process.map do |op|
            op.construct()
        end

        p [curr, results]
        pp ops_to_process
        raise "construction failed, when it shouldnt have" if results.all?(&:nil?)

        point = extract(results)
        value = At.new(curr, point.x, point.y)
        $landmark_mapping[curr] << value
        new_leaves << curr

        $reverse_landmark_adj_list[curr].each do |neighbour|
            q << neighbour
        end
    end

    new_leaves
end


new_leaves = reverse_construct(leaf_nodes, From)
# new_leaves_2 = reverse_construct(new_leaves, DistanceOfFrom)


part1 = "SHOVEL"
puts extract(resolve_all($landmark_mapping[part1]))

# For part2, need to reconstruct iteratively?
# TBC doesnt exist as a node and cannot be constructed

=begin
X => TBC
TBC => MJ => WG => WHGV and SGKTGN
WHGV => PKC and TFHG
SGKTGN => 
=end
# puts $landmark_mapping["RQRV"].resolve()

# part2 = "X"
# pp $landmark_mapping["TBC"]
# puts $landmark_mapping[part2].resolve()
