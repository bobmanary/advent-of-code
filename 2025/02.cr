[
  "inputs/02_test.txt",
  "inputs/02.txt"
].each do |filename|
  ranges = parse(filename)

  p1 = part1(ranges)
  puts "#{filename} part 1: #{p1}"

  p2 = part2(ranges)
  puts "#{filename} part 2: #{p2}"
end


def parse(filename)
  File.read(filename).split(",").map do |range_str|
    values = range_str.split("-").map(&.to_i64)
    {values[0], values[1]}
  end
end

def part1(ranges)
  sum = 0i64
  ranges.each do |a, b|
    dc_a = digit_count(a)
    next if dc_a == digit_count(b) && dc_a.odd?()

    a.upto(b) do |n|
      sum += n if !valid?(n)
    end
  end
  sum
end

def part2(ranges)

  sum = 0i64
  ranges.each do |a, b|
    a.upto(b) do |n|
      sum += n if !valid2?(n)
    end
  end
  sum
end

def valid?(n)
  dc_n = digit_count(n)
  return true if dc_n.odd?()
  left_half = n // (10i64 ** (dc_n // 2i64))
  right_half = n - (left_half * (10i64 ** (dc_n // 2)))
  !(left_half == right_half)
end

def valid2?(n)
  str = n.to_s()
  !str.matches?(/^(\d+)\1+$/)
end

def digit_count(number)
  count = 0
  while number > 0
    number = number // 10
    count += 1
  end
  count
end
