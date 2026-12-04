# Statistics/Histogram.rb
# Statistics::Histogram

require_relative './Bin'
require_relative './Key'

module Statistics
  class Histogram
    attr_reader :bins, :boundaries, :excluded

    def mode
      @bins.max_by(&:count)
    end

    def bin_count
      @bins.size
    end

    def to_s
      max_count = @bins.map(&:count).max
      @bins.map do |bin|
        bar = max_count.zero? ? '' : '*' * ((bin.count.to_f / max_count) * 40).round
        format('%8.2f...%-8.2f | %3d | %s', bin.interval.begin, bin.interval.end, bin.count, bar)
      end.join("\n")
    end

    private

    def initialize(items, boundaries: nil, bin_width: nil, bin_count: nil, method: nil, factor: nil, anchor: nil, keep: false, key: nil, &value_for)
      keyed = keyed(items, value_for: Key.value_for(key, &value_for), keep: keep)
      raise ArgumentError, 'Values must not be empty' if keyed.empty?
      if boundaries
        @boundaries = boundaries.map(&:to_f)
        validate_boundaries({bin_width: bin_width, bin_count: bin_count, method: method, factor: factor, anchor: anchor})
      else
        values = keep ? keyed.map(&:first) : keyed
        @bin_width = Bin.width(values, bin_width: bin_width, bin_count: bin_count, method: method || Bin::DEFAULT_METHOD, factor: factor)
        @boundaries = Bin.boundaries(values, bin_width: @bin_width, anchor: anchor)
      end
      @excluded = 0
      @bins = allocate(keyed, keep: keep)
    end

    # The values are paired with their items only where the bins keep the items.
    def keyed(items, value_for:, keep:)
      value_for ||= ->(item){item}
      if keep
        items.map{|item| [value_for.call(item).to_f, item]}.sort_by(&:first)
      else
        items.map{|item| value_for.call(item).to_f}.sort
      end
    end

    def validate_boundaries(others)
      given = others.reject{|_name, value| value.nil?}.keys
      raise ArgumentError, "boundaries: cannot be combined with #{given.map{|name| "#{name}:"}.join(', ')}" unless given.empty?
      raise ArgumentError, 'Boundaries must number at least two' if @boundaries.size < 2
      raise ArgumentError, 'Boundaries must ascend' unless @boundaries.each_cons(2).all?{|lower, upper| lower < upper}
    end

    def allocate(keyed, keep:)
      bins = @boundaries.each_cons(2).map{|lower, upper| Bin.new(lower...upper, keep: keep)}
      # A bare value, unpaired, leaves item nil, which a bin that doesn't keep items ignores.
      keyed.each do |value, item|
        bin = bin_for(value, bins)
        if bin
          bin.add(item)
        else
          @excluded += 1
        end
      end
      bins
    end

    # Even bins are found by arithmetic, clamped to the outer bins. Uneven ones
    # are searched for, and a value outside the outer boundaries has no bin.
    def bin_for(value, bins)
      return Bin.bin_for_value(value, bins, @boundaries.first, @bin_width) if @bin_width
      index = @boundaries.bsearch_index{|boundary| boundary > value}
      (index && index > 0) ? bins[index - 1] : nil
    end
  end
end
