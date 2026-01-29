require "./unicode_width/version"
require "./unicode_width/tables"

module UnicodeWidth
  # Returns the display width of a single character.
  # Wide (East Asian W/F) characters return 2.
  # Zero-width characters (combining marks, control chars, etc.) return 0.
  # All others return 1.
  def self.width(char : Char) : Int32
    cp = char.ord.to_u32
    return 0 if cp < 0x20 # C0 control characters
    return 0 if binary_search?(ZERO_WIDTH_RANGES, cp)
    return 2 if binary_search?(WIDE_RANGES, cp)
    1
  end

  # Returns the total display width of a string.
  def self.width(str : String) : Int32
    total = 0
    str.each_char { |char| total += width(char) }
    total
  end

  # Truncates a string to fit within max_width display columns.
  # Returns the truncated string.
  def self.truncate(str : String, max_width : Int32) : String
    return "" if max_width <= 0
    current = 0
    result = String::Builder.new
    str.each_char do |char|
      w = width(char)
      break if current + w > max_width
      result << char
      current += w
    end
    result.to_s
  end

  # Pads a string with spaces to reach target_width display columns.
  def self.pad(str : String, target_width : Int32) : String
    padding = target_width - width(str)
    return str if padding <= 0
    str + " " * padding
  end

  private def self.binary_search?(ranges : Array({UInt32, UInt32}), cp : UInt32) : Bool
    lo = 0
    hi = ranges.size - 1
    while lo <= hi
      mid = (lo + hi) >> 1
      range = ranges.unsafe_fetch(mid)
      if cp < range[0]
        hi = mid - 1
      elsif cp > range[1]
        lo = mid + 1
      else
        return true
      end
    end
    false
  end
end
