lines = File.readlines("inputs/day8.txt", chomp: true)

$PART2_EXTRA = 100000000000000

seed = lines[0].split(": ")[1]
start = lines[1].split(": ")[1].to_i
length = lines[2].split(": ")[1].to_i

# I HATE RUBY END INCLUSIVE SLICING FRICKKKKKKK
def part1(seed, start, length)
    string = "."
    string << seed

    iteration = 1
    while string.length < start + length + 1
        string << string[iteration..iteration+iteration-1].reverse!
        iteration += 1
    end

    # puts string
    p string
    string[start..start + length - 1]
end

def triangle_number(n)
    (n * (n + 1)).div(2)
end

def find_closest_triangle_number(p)
    lo = 1
    hi = p

    while lo < hi
        mid = (lo + hi).div(2)

        if triangle_number(mid) < p
            lo = mid + 1
        else 
            hi = mid
        end
    end

    return lo
end

def get_char(seed, p)
    seed_length = seed.length

    while p > seed_length
        p_prime = p - seed_length

        # which triangle number group does p_prime come from
        n = find_closest_triangle_number(p_prime)
        if triangle_number(n) < p_prime
            n += 1
        end

        ind_in_group = p_prime - triangle_number(n - 1)
        came_from = n + (n - ind_in_group)

        p = came_from
    end

    seed[p - 1]
end

def part2(seed, start, length)
    (start..start+length - 1).map do |p|
        get_char(seed, p)
    end.join("")
end

puts part1(seed, start, length)
puts part2(seed, start + $PART2_EXTRA, length)