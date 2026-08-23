sections = File.read("./inputs/day1.txt").split("\n\n")
# use .each when you dont want the result to be collected, use .map when you do!
totals = sections.map do |section| # Note: .map collects return values while .each does not
    section.split.map(&:to_i).sum
end
puts totals.length
puts totals.max(3).sum