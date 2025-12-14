[
  "inputs/01_test.txt",
  "inputs/01.txt"
].each do |filename|
  rotations = parse(filename)

  p1 = part1(rotations)
  puts "#{filename} part 1: #{p1}"

  p2 = part2(rotations)
  puts "#{filename} part 2: #{p2}"
end

LEFT = -1
RIGHT = 1

class Dial
  getter position : Int32
  getter zero_count : Int32

  def initialize()
    @position = 50
    @zero_count = 0
  end

  def rotate(direction, steps, count_all_zeroes : Bool)
    steps.times do
      @position += direction
      if @position < 0
        @position = 99
      elsif @position > 99
        @position = 0
      end
      if @position == 0 && count_all_zeroes
        @zero_count += 1
      end
    end
    if @position == 0 && !count_all_zeroes
      @zero_count += 1
    end
  end
end

def parse(filename)
  File.read(filename).lines.map do |line|
    {line[0] == 'L' ? LEFT : RIGHT, line[1..].to_i32}
  end
end

def part1(rotations)
  dial = Dial.new
  rotations.each do |direction, steps|
    dial.rotate(direction, steps, false)
  end
  dial.zero_count
end

def part2(rotations)
  dial = Dial.new
  rotations.each do |direction, steps|
    dial.rotate(direction, steps, true)
  end
  dial.zero_count
end