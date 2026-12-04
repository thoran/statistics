# test/Statistics/Skewness_test.rb

require 'minitest/autorun'

require_relative '../../lib/Statistics/Skewness'

describe Statistics::Skewness do
  describe '.of' do
    it 'returns zero for symmetric values' do
      values = [1, 2, 2, 3, 3, 3, 4, 4, 5]
      _(Statistics::Skewness.of(values)).must_be_close_to 0.0
      _(Statistics::Skewness.of(values, sample: true)).must_be_close_to 0.0
    end

    it 'is positive for values with a longer tail to the right' do
      _(Statistics::Skewness.of([1, 1, 1, 2, 2, 3, 9])).must_be :>, 0
    end

    it 'is negative for values with a longer tail to the left' do
      _(Statistics::Skewness.of([1, 7, 8, 8, 9, 9, 9])).must_be :<, 0
    end

    # [1, 2, 3, 4, 10]: mean 4, deviations -3, -2, -1, 0, 6; m2 = 50/5 = 10,
    # m3 = 180/5 = 36.
    it 'calculates population skewness by default' do
      _(Statistics::Skewness.of([1, 2, 3, 4, 10])).must_be_close_to 36 / 10 ** 1.5
    end

    # G1 = g1 * sqrt(n(n - 1)) / (n - 2) = 36 / 10 ** 1.5 * sqrt(20) / 3 = 1.2 * sqrt(2).
    it 'calculates sample skewness when requested' do
      _(Statistics::Skewness.of([1, 2, 3, 4, 10], sample: true)).must_be_close_to 1.2 * Math.sqrt(2)
    end

    it 'is unaffected by a change of scale and location' do
      values = [1, 2, 3, 4, 10]
      _(Statistics::Skewness.of(values.map{|v| v * 100 + 7})).must_be_close_to Statistics::Skewness.of(values)
    end

    it 'raises when the values are constant' do
      _(proc{Statistics::Skewness.of([7, 7, 7])}).must_raise ArgumentError
    end

    it 'raises for a sample of fewer than three values' do
      _(proc{Statistics::Skewness.of([1, 2], sample: true)}).must_raise ArgumentError
    end
  end
end
