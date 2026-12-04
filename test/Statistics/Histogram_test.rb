# test/Statistics/Histogram_test.rb

require 'minitest/autorun'

require_relative '../../lib/Statistics/Histogram'
require_relative '../../lib/Statistics/Mean'

describe Statistics::Histogram do
  describe 'with default bin width' do
    before do
      @values = (1..25).to_a
      @histogram = Statistics::Histogram.new(@values)
    end

    it 'creates bins' do
      _(@histogram.bins).wont_be_empty
    end

    it 'allocates all values' do
      total = @histogram.bins.map(&:count).sum
      _(total).must_equal @values.size
    end

    it 'uses square root rule for bin count' do
      _((@histogram.bin_count - Math.sqrt(@values.size).ceil).abs).must_be :<=, 1
    end
  end

  describe 'with explicit bin_width' do
    before do
      @values = (1..10).to_a
      @histogram = Statistics::Histogram.new(@values, bin_width: 5.0)
    end

    it 'creates bins of the specified width' do
      _(@histogram.bins.first.width.round(10)).must_equal 5.0
    end

    it 'allocates all values' do
      total = @histogram.bins.map(&:count).sum
      _(total).must_equal @values.size
    end
  end

  describe 'with explicit bin_count' do
    before do
      @values = (1..10).to_a
      @histogram = Statistics::Histogram.new(@values, bin_count: 3)
    end

    it 'creates approximately the requested number of bins' do
      _((@histogram.bin_count - 3).abs).must_be :<=, 1
    end

    it 'allocates all values' do
      total = @histogram.bins.map(&:count).sum
      _(total).must_equal @values.size
    end
  end

  describe '#mode' do
    it 'returns the bin with the highest count' do
      values = [1, 1, 1, 1, 5, 5, 10]
      histogram = Statistics::Histogram.new(values, bin_width: 3.0)
      mode_bin = histogram.mode
      _(mode_bin.interval.cover?(1)).must_equal true
    end
  end

  describe '#bin_count' do
    it 'returns the number of bins' do
      values = [1, 2, 3, 4, 5]
      histogram = Statistics::Histogram.new(values, bin_count: 2)
      _(histogram.bin_count).must_be :>=, 1
    end
  end

  describe '#boundaries' do
    before do
      @values = [5, 10, 15, 20]
      @histogram = Statistics::Histogram.new(@values, bin_width: 5.0)
    end

    it 'starts at the minimum value' do
      _(@histogram.boundaries.first).must_equal 5.0
    end

    it 'extends past the maximum value' do
      _(@histogram.boundaries.last).must_be :>=, 20.0
    end

    it 'has one more boundary than bins' do
      _(@histogram.boundaries.size).must_equal @histogram.bin_count + 1
    end
  end

  describe '#to_s' do
    before do
      @values = [1, 2, 3, 4, 5]
      @histogram = Statistics::Histogram.new(@values, bin_count: 2)
    end

    it 'returns a string' do
      _(@histogram.to_s).must_be_kind_of String
    end

    it 'contains bar characters' do
      _(@histogram.to_s).must_include '*'
    end
  end

  describe 'with identical values' do
    before do
      @values = [5, 5, 5, 5, 5]
      @histogram = Statistics::Histogram.new(@values)
    end

    it 'does not raise' do
      _(@histogram.bins).wont_be_empty
    end

    it 'puts all values in one bin' do
      _(@histogram.bins.map(&:count).sum).must_equal 5
    end
  end

  describe 'with empty values' do
    it 'raises ArgumentError' do
      _{Statistics::Histogram.new([])}.must_raise ArgumentError
    end
  end

  describe 'with a single value' do
    it 'creates a histogram with one bin' do
      histogram = Statistics::Histogram.new([42])
      _(histogram.bins.map(&:count).sum).must_equal 1
    end
  end

  describe 'with method: :tuneable_root' do
    it 'passes factor through to Bin.width' do
      values = (1..100).to_a
      h_default = Statistics::Histogram.new(values, method: :tuneable_root)
      h_custom = Statistics::Histogram.new(values, method: :tuneable_root, factor: 4.0)
      _(h_default.bins.first.width).must_be_close_to Statistics::Bin.width(values.map(&:to_f), method: :tuneable_root)
      _(h_custom.bins.first.width).must_be_close_to Statistics::Bin.width(values.map(&:to_f), method: :tuneable_root, factor: 4.0)
    end
  end

  describe 'with float values' do
    it 'handles floats correctly' do
      values = [1.1, 2.2, 3.3, 4.4, 5.5, 6.6, 7.7, 8.8, 9.9]
      histogram = Statistics::Histogram.new(values, bin_width: 3.0)
      total = histogram.bins.map(&:count).sum
      _(total).must_equal values.size
    end
  end

  describe 'with keep: true' do
    before do
      @values = [1, 2, 3, 6, 7, 11]
      @histogram = Statistics::Histogram.new(@values, bin_width: 5.0, keep: true)
    end

    it 'keeps in each bin the values which fell into it' do
      _(@histogram.bins.map(&:items)).must_equal [[1, 2, 3], [6, 7], [11]]
    end

    it 'keeps as many items as it counts' do
      _(@histogram.bins.map{|bin| bin.items.size}).must_equal @histogram.bins.map(&:count)
    end
  end

  describe 'without keep:' do
    it 'keeps no items' do
      histogram = Statistics::Histogram.new([1, 2, 3], bin_width: 1.0)
      _(histogram.bins.map(&:items).compact).must_be_empty
    end

    it 'keeps nothing which grows with the number of values' do
      histogram = Statistics::Histogram.new((1..1000).to_a, bin_width: 100.0){|v| v}
      _(histogram.instance_variables.sort).must_equal [:@bin_width, :@bins, :@boundaries, :@excluded]
    end
  end

  describe 'with a block' do
    before do
      @record = Struct.new(:price, :margin)
      @records = [
        @record.new(1.5, 0.1),
        @record.new(1.9, 0.3),
        @record.new(3.0, 0.2),
        @record.new(5.0, 0.4),
        @record.new(7.5, 0.6),
      ]
    end

    it 'bins each item by the number the block gives' do
      histogram = Statistics::Histogram.new(@records, bin_width: 1.0, anchor: 0, keep: true){|r| Math.log2(r.price)}
      _(histogram.bins.map{|bin| bin.items.map(&:price)}).must_equal [[1.5, 1.9], [3.0], [5.0, 7.5]]
    end

    it 'lets a value be averaged per bin' do
      histogram = Statistics::Histogram.new(@records, bin_width: 1.0, anchor: 0, keep: true){|r| Math.log2(r.price)}
      means = histogram.bins.map{|bin| Statistics::Mean.of(bin.items.map(&:margin))}
      _(means.map{|m| m.round(10)}).must_equal [0.2, 0.2, 0.5]
    end

    it 'counts without keeping' do
      histogram = Statistics::Histogram.new(@records, bin_width: 1.0, anchor: 0){|r| Math.log2(r.price)}
      _(histogram.bins.map(&:count)).must_equal [2, 1, 2]
      _(histogram.bins.first.items).must_be_nil
    end

    it 'counts the same whether or not it keeps' do
      values = (1..200).map{|v| (v * 7919 % 211) * 0.37}
      [{bin_width: 3.0, anchor: 0}, {method: :freedman_diaconis}, {boundaries: [5, 10, 20, 40]}].each do |options|
        counting = Statistics::Histogram.new(values, **options){|v| v * 2}
        keeping = Statistics::Histogram.new(values, **options, keep: true){|v| v * 2}
        _(counting.boundaries).must_equal keeping.boundaries
        _(counting.bins.map(&:count)).must_equal keeping.bins.map(&:count)
        _(counting.excluded).must_equal keeping.excluded
      end
    end
  end

  describe 'with key:' do
    before do
      @sales = [
        {price: 1.5, margin: 0.1},
        {price: 1.9, margin: 0.3},
        {price: 3.0, margin: 0.2},
        {price: 5.0, margin: 0.4},
      ]
    end

    it 'bins each item by the value at the key, keeping the items' do
      histogram = Statistics::Histogram.new(@sales, bin_width: 2.0, anchor: 0, keep: true, key: :price)
      _(histogram.bins.map{|bin| bin.items.map{|sale| sale[:margin]}}).must_equal [[0.1, 0.3], [0.2], [0.4]]
    end

    it 'bins as the block reading the key does' do
      keyed = Statistics::Histogram.new(@sales, bin_count: 3, key: :price)
      blocked = Statistics::Histogram.new(@sales, bin_count: 3){|sale| sale[:price]}
      _(keyed.boundaries).must_equal blocked.boundaries
      _(keyed.bins.map(&:count)).must_equal blocked.bins.map(&:count)
    end

    it 'raises given a block as well' do
      _{Statistics::Histogram.new(@sales, key: :price){|sale| sale[:price]}}.must_raise ArgumentError
    end
  end

  describe 'with anchor:' do
    before do
      @values = [1.01, 2.5, 3.9, 4.2, 9.7]
    end

    it 'puts the boundaries on multiples of bin_width from the anchor' do
      histogram = Statistics::Histogram.new(@values, bin_width: 2.0, anchor: 0)
      _(histogram.boundaries).must_equal [0.0, 2.0, 4.0, 6.0, 8.0, 10.0]
    end

    it 'counts every value in the bin covering it' do
      histogram = Statistics::Histogram.new(@values, bin_width: 2.0, anchor: 0)
      _(histogram.bins.map(&:count)).must_equal [1, 2, 1, 0, 1]
    end

    it 'gives bands which double in the original units when binning logarithms' do
      prices = [1.2, 1.9, 2.0, 3.3, 4.0, 7.9, 8.0, 15.0]
      histogram = Statistics::Histogram.new(prices, bin_width: Math.log(2), anchor: 0, keep: true){|price| Math.log(price)}
      _(histogram.bins.map{|bin| Math.exp(bin.interval.begin).round(10)}).must_equal [1.0, 2.0, 4.0, 8.0]
      _(histogram.bins.map(&:items)).must_equal [[1.2, 1.9], [2.0, 3.3], [4.0, 7.9], [8.0, 15.0]]
    end

    it 'takes its width from bin_count: and aligns that' do
      histogram = Statistics::Histogram.new(@values, bin_count: 4, anchor: 0)
      w = (9.7 - 1.01) / 4
      _(histogram.bins.first.width).must_be_close_to w
      _((histogram.boundaries.first / w).round(9) % 1).must_equal 0.0
      _(histogram.bins.map(&:count).sum).must_equal @values.size
    end

    it 'works with every bin width method' do
      values = (1..50).map{|v| v * 1.37}
      Statistics::Bin::METHODS.each do |method|
        histogram = Statistics::Histogram.new(values, method: method, anchor: 0)
        histogram.bins.each do |bin|
          _(bin.count).must_equal values.count{|value| bin.interval.cover?(value)}
        end
      end
    end

    it 'leaves the boundaries starting at the minimum value without it' do
      _(Statistics::Histogram.new(@values, bin_width: 2.0).boundaries.first).must_equal 1.01
    end
  end

  describe 'with boundaries:' do
    before do
      @values = [0.5, 1, 1.5, 2, 2.9, 4, 7, 12, 60]
    end

    it 'makes a bin between each pair of boundaries' do
      histogram = Statistics::Histogram.new(@values, boundaries: [1, 2, 3, 5, 10, 20, 50])
      _(histogram.bins.map(&:interval)).must_equal [1.0...2.0, 2.0...3.0, 3.0...5.0, 5.0...10.0, 10.0...20.0, 20.0...50.0]
    end

    it 'counts each value in the bin covering it' do
      histogram = Statistics::Histogram.new(@values, boundaries: [1, 2, 3, 5, 10, 20, 50])
      _(histogram.bins.map(&:count)).must_equal [2, 2, 1, 1, 1, 0]
    end

    it 'keeps in each bin the values which fell into it' do
      histogram = Statistics::Histogram.new(@values, boundaries: [1, 2, 3, 5, 10, 20, 50], keep: true)
      _(histogram.bins.map(&:items)).must_equal [[1, 1.5], [2, 2.9], [4], [7], [12], []]
    end

    it 'counts the values outside the outer boundaries as excluded' do
      histogram = Statistics::Histogram.new(@values, boundaries: [1, 2, 3, 5, 10, 20, 50])
      _(histogram.excluded).must_equal 2
      _(histogram.bins.map(&:count).sum).must_equal @values.size - 2
    end

    it 'excludes a value on the last boundary, the bins being half-open' do
      histogram = Statistics::Histogram.new([1, 2, 3], boundaries: [1, 2, 3])
      _(histogram.bins.map(&:count)).must_equal [1, 1]
      _(histogram.excluded).must_equal 1
    end

    it 'leaves the top bin open with an infinite last boundary' do
      histogram = Statistics::Histogram.new(@values, boundaries: [1, 2, 3, 5, 10, 20, 50, Float::INFINITY])
      _(histogram.bins.last.count).must_equal 1
      _(histogram.excluded).must_equal 1
    end

    it 'bins what the block gives' do
      record = Struct.new(:price, :margin)
      records = [record.new(1.5, 0.1), record.new(2.5, 0.3), record.new(2.8, 0.5), record.new(9.0, 0.2)]
      histogram = Statistics::Histogram.new(records, boundaries: [1, 2, 3, 10], keep: true){|r| r.price}
      means = histogram.bins.map{|bin| Statistics::Mean.of(bin.items.map(&:margin))}
      _(means.map{|m| m.round(10)}).must_equal [0.1, 0.4, 0.2]
    end

    it 'does not raise where every value is excluded' do
      histogram = Statistics::Histogram.new([100, 200], boundaries: [1, 2])
      _(histogram.excluded).must_equal 2
      _(histogram.to_s).must_be_kind_of String
    end

    it 'raises when combined with a way of choosing the width or alignment' do
      [{bin_width: 1.0}, {bin_count: 3}, {method: :scott}, {factor: 3.0}, {anchor: 0}].each do |option|
        error = _{Statistics::Histogram.new(@values, boundaries: [1, 2], **option)}.must_raise ArgumentError
        _(error.message).must_include "#{option.keys.first}:"
      end
    end

    it 'names every option it is combined with' do
      error = _{Statistics::Histogram.new(@values, boundaries: [1, 2], bin_width: 1.0, anchor: 0)}.must_raise ArgumentError
      _(error.message).must_include 'bin_width:, anchor:'
    end

    it 'raises for fewer than two boundaries' do
      _{Statistics::Histogram.new(@values, boundaries: [1])}.must_raise ArgumentError
    end

    it 'raises for boundaries which do not ascend' do
      _{Statistics::Histogram.new(@values, boundaries: [1, 3, 2])}.must_raise ArgumentError
      _{Statistics::Histogram.new(@values, boundaries: [1, 2, 2])}.must_raise ArgumentError
    end
  end

  describe 'without boundaries:' do
    it 'excludes nothing' do
      _(Statistics::Histogram.new([1, 2, 3]).excluded).must_equal 0
    end
  end
end
