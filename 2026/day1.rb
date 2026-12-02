ids = File.readlines("inputs/day1.txt", chomp: true).map{|line| line.to_i}

max = ids.max()
freq = Array.new(max + 1, 0)

ids.map{|id| freq[id] += 1}
freq = freq.each_with_index.filter{|val, ind| val != 0}

top_3_max = freq.max_by(3){|val, ind| val} # outputs in [index, value] tuples
# puts top_3.inspect
product_max = top_3_max.map(&:last).reduce(1, :*)

top_3_min = freq.min_by(3){|val, ind| val} # outputs in [index, value] tuples
product_min = top_3_min.map(&:last).reduce(1, :*)
puts product_max, product_min