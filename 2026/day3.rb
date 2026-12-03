$lines = File.readlines("inputs/day3.txt", chomp: true)

$R = $lines.length
$C = $lines[0].length

def part1()
    # ICL if this is idiomatic ruby, im gonna be a hater soon LMFAO
    counter = 0
    $R.times do |r|
        $C.times do |c|
            iter_times = [$R - r, $C - c].min() - 1
            (1..iter_times).each do |l|
                counter += ($lines[r][c] == "#" && $lines[r + l][c] == "#" && $lines[r][c + l] == "#" && $lines[r + l][c + l] == "#") ? 1 : 0
            end
        end
    end
    counter
end

# Note: points are vectors as well!!
Vector = Data.define(:x, :y) do
  # Define the subtraction operator (-)
  def -(other)
    self.class.new(x - other.x, y - other.y)
  end
  
  def +(other)
    self.class.new(x + other.x, y + other.y)
  end

  def *(other)
    x * other.x + y * other.y
  end

  # Note: we intentionally avoid performing /2 on top of midpoint as well as sqrt on top of length since we will be comparing them
  # By equality, we are able to multiply both sides by 2 or square both sides to cancel out the operation
  def self.midpoint(this, that)
    new(this.x + that.x, this.y + that.y)
  end

  def length() 
    x**2 + y**2
  end
end

# Main idea: the dot product of the diagonals of a square is 0
# I think idea is essentially to find every pair of point, find its vector
# for each pair of point-pair vector, we take their dot product
def part2()
    points = []
    $R.times do |r|
        $C.times do |c|
            if $lines[r][c] == "#"
                points << Vector.new(r, c)
            end
        end
    end

    # NOTE: big optimization with hashmap to group points together instead of blindly checking all pairs of vectors
    # (which would be impossible, since there are ~10^3 points, creating ~10^6 vectors and hence ~10^12 vector pairs, if you brute forced the pairs)
    # This leans off the property that for squares, 3 things are true:
    # 1. the inner product of their diagonals is 0
    # 2. the length of their diagonals are the same
    # 3. if we have two pairs of points that form a square, they will have the same midpoint
    # So we can use property 2 and 3 as filters to group pairs of points (as well as their vectors) together
    midpoint_map = Hash.new { |h, k| h[k] = [] } # default hashmap constructor
    points_len = points.length - 1
    for i in 0..points_len do 
        for j in i+1..points_len do 
            p1 = points[i]
            p2 = points[j]
            vector = p1 - p2
            midpoint = Vector.midpoint(p1, p2)
            
            midpoint_map[[midpoint, vector.length]] << vector # << operator to append to array
        end
    end

    counter = 0
    midpoint_map.each_key.each_with_index do |key, ind|
        mapped_points = midpoint_map[key]
        
        mapped_points_length = mapped_points.length - 1
        for i in 0..mapped_points_length do
            for j in i+1..mapped_points_length do 
                counter += mapped_points[i] * mapped_points[j] == 0 ? 1 : 0
            end
        end
    end

    counter
end

puts part1()
puts part2()