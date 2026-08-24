# Note: ruby distinguishes => from : due to the differences between a string and a symbol!
hand_point_mapping = {
    "X" => 0, # Rock
    "Y" => 3, # Paper
    "Z" => 6, # Scissor 
    "A" => 1, # Rock
    "B" => 2, # Paper
    "C" => 3 # Scissor 
}

game_positions = {
    "A" => { # Rock
        "X" => "C",
        "Y" => "A",
        "Z" => "B"
    },
    "B" => { # Paper
        "X" => "A",
        "Y" => "B",
        "Z" => "C"
    },
    "C" => { # Scissor
        "X" => "B",
        "Y" => "C",
        "Z" => "A"
    }
}



points = File.foreach("./inputs/day2.txt", chomp: true).map do |line| 
    opp, mine = line.split
    hand_point_mapping[mine] + hand_point_mapping[game_positions[opp][mine]]
end

puts points.sum
