Vector = Data.define(:x, :y) do
  include Comparable

  def <=>(other)
    return nil unless other.is_a?(Vector)
    
    [x, y] <=> [other.x, other.y]
  end

  def -(other)
    self.class.new(x - other.x, y - other.y)
  end
  
  def +(other)
    self.class.new(x + other.x, y + other.y)
  end

  def *(other)
    x * other.x + y * other.y
  end

  def self.midpoint(this, that)
    new((this.x + that.x) / 2, (this.y + that.y) / 2)
  end

  def self.midpoint_no_div(this, that)
    new(this.x + that.x, this.y + that.y)
  end

  def self.manhatten_distance(this, that)
    (this.x - that.x).abs + (this.y - that.y).abs
  end

  def length() 
    x**2 + y**2
  end

  def to_s
    "(#{x},#{y})"
  end

  def to_ary
    [x, y]
  end
end