require "matrix"
require_relative "utils/vector.rb"


# Idea: walking the traversal tree
# - Starting at SHOVEL, we can find its location by walking down its nodes
# - all nodes with actual coordinates are like leaves in the tree
$landmark_mapping = Hash.new { |h, k| h[k] = []}
$global_memo_table = {}

# Abstract class
class Op
    def resolve
        raise NotImplementedError, "#{self.class} must implement #resolve"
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

        $global_memo_table[name] = Utils::Vector.new(x, y)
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

        $global_memo_table[name] = Utils::Vector.midpoint(p1, p2)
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

        $global_memo_table[name] = p1 + Utils::Vector.new(x, y)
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
            break
        end
    end
end

part1 = "SHOVEL"
puts extract(resolve_all($landmark_mapping[part1])).to_s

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
