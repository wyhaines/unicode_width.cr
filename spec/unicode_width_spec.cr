require "./spec_helper"

describe UnicodeWidth do
  describe ".width(Char)" do
    it "returns 1 for ASCII characters" do
      UnicodeWidth.width('a').should eq(1)
      UnicodeWidth.width('Z').should eq(1)
      UnicodeWidth.width('0').should eq(1)
      UnicodeWidth.width(' ').should eq(1)
      UnicodeWidth.width('~').should eq(1)
    end

    it "returns 2 for CJK characters" do
      UnicodeWidth.width('\u{4e2d}').should eq(2) # 中
      UnicodeWidth.width('\u{6587}').should eq(2) # 文
      UnicodeWidth.width('\u{3042}').should eq(2) # あ (hiragana)
      UnicodeWidth.width('\u{30A2}').should eq(2) # ア (katakana)
    end

    it "returns 2 for fullwidth characters" do
      UnicodeWidth.width('\u{FF01}').should eq(2) # ！
      UnicodeWidth.width('\u{FF21}').should eq(2) # Ａ
    end

    it "returns 2 for Hangul syllables" do
      UnicodeWidth.width('\u{AC00}').should eq(2) # 가
      UnicodeWidth.width('\u{D7A3}').should eq(2) # last Hangul syllable
    end

    it "returns 0 for combining marks" do
      UnicodeWidth.width('\u{0300}').should eq(0) # combining grave accent
      UnicodeWidth.width('\u{036F}').should eq(0) # combining latin small letter x
    end

    it "returns 0 for zero-width characters" do
      UnicodeWidth.width('\u{200B}').should eq(0) # zero-width space
      UnicodeWidth.width('\u{200D}').should eq(0) # zero-width joiner
      UnicodeWidth.width('\u{FEFF}').should eq(0) # BOM
    end

    it "returns 0 for C0 control characters" do
      UnicodeWidth.width('\u{0000}').should eq(0)
      UnicodeWidth.width('\u{001F}').should eq(0)
    end

    it "returns 0 for soft hyphen" do
      UnicodeWidth.width('\u{00AD}').should eq(0)
    end
  end

  describe ".width(String)" do
    it "returns correct width for ASCII strings" do
      UnicodeWidth.width("hello").should eq(5)
    end

    it "returns correct width for mixed-width strings" do
      UnicodeWidth.width("a中b").should eq(4) # 1 + 2 + 1
      UnicodeWidth.width("中文").should eq(4)  # 2 + 2
    end

    it "returns 0 for empty string" do
      UnicodeWidth.width("").should eq(0)
    end

    it "handles strings with combining marks" do
      # e + combining acute = 1 + 0
      UnicodeWidth.width("e\u{0301}").should eq(1)
    end
  end

  describe ".truncate" do
    it "truncates ASCII strings" do
      UnicodeWidth.truncate("hello", 3).should eq("hel")
    end

    it "truncates at CJK character boundaries" do
      UnicodeWidth.truncate("中文字", 4).should eq("中文")
      UnicodeWidth.truncate("中文字", 3).should eq("中")
    end

    it "does not split wide characters" do
      UnicodeWidth.truncate("中文", 1).should eq("")
      UnicodeWidth.truncate("中文", 3).should eq("中")
    end

    it "returns empty for max_width 0" do
      UnicodeWidth.truncate("hello", 0).should eq("")
    end

    it "returns full string if within width" do
      UnicodeWidth.truncate("hi", 5).should eq("hi")
    end
  end

  describe ".pad" do
    it "pads ASCII strings" do
      result = UnicodeWidth.pad("hi", 5)
      result.should eq("hi   ")
    end

    it "pads accounting for wide characters" do
      result = UnicodeWidth.pad("中", 4)
      result.should eq("中  ")
      UnicodeWidth.width(result).should eq(4)
    end

    it "does not pad if already at target" do
      UnicodeWidth.pad("hello", 5).should eq("hello")
    end

    it "does not pad if exceeding target" do
      UnicodeWidth.pad("hello!", 3).should eq("hello!")
    end
  end
end
