operations = File.read("inputs/day5.txt", chomp: true)
# REMEMBER THERE ARE NO COLONS IN RUBY!!!

# Operators 
append_possible = operations.scan(/\[(\d)\]/).each.map { |arr| arr.map { |n| n.to_i } }
def append(a, current)
    if current == 0
        return a
    end

    return current * 10 + a
end

multiply_possible = operations.scan(/\[\*(\d)\]/).each.map { |arr| arr.map { |n| n.to_i } }
def multiply(a, current)
    return current * a 
end

divide_possible = operations.scan(/\[\/(\d)\]/).each.map { |arr| arr.map { |n| n.to_i } }
def divide(a, current)
    return current.div(a)
end

replace_possible = operations.scan(/\[(\d)->(\d)\]/).each.map { |arr| arr.map { |n| n.to_i }}
def replace(a, b, current)
    return current.to_s.gsub(a.to_s, b.to_s).to_i
end

def oct(current)
    oct_rep = 0

    while current > 0
        oct_rep *= 10
        oct_rep += current % 8
        current = current.div(8)
    end

    oct_rep = oct_rep.to_s.reverse.to_i
    return oct_rep
end

def bksp(current)
    return current.div(10)
end

$operators = [
    [append_possible, method(:append)],
    [multiply_possible, method(:multiply)],
    [divide_possible, method(:divide)],
    [replace_possible, method(:replace)],
    [[nil], method(:oct)],
    [[nil], method(:bksp)]
]

def limit_display_val(old, new, digits)
    if new.to_s.length > digits
        return old
    end

    return new
end

def solve(operation_limit, digit_limit)
    # Start at 0
    seen = Set.new()
    q = [[0, 0]] # [val, operations_used]
    
    # Implementation note:
    # Not sure why my DFS fails, probably something to do with possible ways to generate a number
    # e.g. if a number like 99 was generated with 3 operations in the first branch the traversal goes down, 
    # 99 will never be reached using 2 operations in future branches
    # There's probably ways to get around this by storing tuples in the seen array
    while not q.empty?
        curr, operations = q.shift
        # puts "#{curr}, #{operations}"
        next if seen.include?(curr) or operations > operation_limit # LMFAO, the function name literally contains ?

        seen.add(curr)
    
        # Perform operations on curr
        $operators.map do |possible, func|
            possible.each do |p| 
                if p == nil
                    q << [limit_display_val(curr, func.call(curr), digit_limit), operations + 1]
                else 
                    q << [limit_display_val(curr, func.call(*p, curr),digit_limit), operations + 1]
                end
            end
        end
    end

    # p seen
    return seen.sum
end

puts solve(3, Float::INFINITY)
puts solve(Float::INFINITY, 4)


