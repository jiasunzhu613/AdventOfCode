$distances = {
    "r" => 0,
    "o" => 1,
    "y" => 2, 
    "g" => 3, 
    "b" => 4, 
    "v" => 5
}

waypoints = File.read("inputs/day2.txt", chomp: true)

def part1(waypoints)
    current_waypoint = "r"
    distance_traveled = waypoints.each_char.map do |char|
        if char == current_waypoint
            traveled = 6
        else
            traveled = ($distances[char] - $distances[current_waypoint]) % 6
        end 
        
        current_waypoint = char
        traveled
    end.sum
end

def part2(waypoints)
    freq = Array.new(6, 0);
    waypoints.each_char.map{|char| freq[$distances[char]] += 1}
    
    # Always place all the reds first, then place all the waypoints in reverse order from red
    current_waypoint = "r"
    distance_traveled = 6 * freq[$distances["r"]]
    $distances.to_a.reverse.filter{|k, v| k != "r"}.map do |k, v| 
        next if freq[$distances[k]] == 0

        # puts [k, v, freq[$distances[k]]].inspect
        distance_traveled += ($distances[k] - $distances[current_waypoint]) % 6
        distance_traveled += 6 * (freq[$distances[k]] - 1)
        current_waypoint = k
    end
    distance_traveled
end

puts part1(waypoints)
puts part2(waypoints)