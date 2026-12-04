# test/Statistics/Kurtosis_test.rb

require 'minitest/autorun'

require_relative '../../lib/Statistics/Kurtosis'

describe Statistics::Kurtosis do
  describe '.of' do
    # The discrete uniform 1..n has excess kurtosis -6(n² + 1) / 5(n² - 1),
    # tending to -1.2 as n grows.
    it 'returns the excess kurtosis of a discrete uniform set' do
      _(Statistics::Kurtosis.of(1..5)).must_be_close_to(-1.3)
      _(Statistics::Kurtosis.of(1..10)).must_be_close_to(-606.0 / 495)
    end

    it 'is negative for a flattened peak' do
      _(Statistics::Kurtosis.of([1, 1, 1, 9, 9, 9])).must_be :<, 0
    end

    it 'is positive for a sharp peak with heavy tails' do
      _(Statistics::Kurtosis.of([0, 5, 5, 5, 5, 5, 5, 5, 5, 10])).must_be :>, 0
    end

    # [1, 2, 3, 4, 10]: mean 4, deviations -3, -2, -1, 0, 6; m2 = 50/5 = 10,
    # m4 = 1394/5 = 278.8.
    it 'calculates population excess kurtosis by default' do
      _(Statistics::Kurtosis.of([1, 2, 3, 4, 10])).must_be_close_to 278.8 / 100 - 3
    end

    # G2 = ((n + 1) g2 + 6)(n - 1) / ((n - 2)(n - 3)) = (6 * -0.212 + 6) * 4 / 6;
    # and, as n(n + 1) / ((n - 1)(n - 2)(n - 3)) * Σd⁴ / s⁴ - 3(n - 1)² / ((n - 2)(n - 3)),
    # 1.25 * 1394 / 156.25 - 8.
    it 'calculates sample excess kurtosis when requested' do
      _(Statistics::Kurtosis.of([1, 2, 3, 4, 10], sample: true)).must_be_close_to 3.152
    end

    it 'is unaffected by a change of scale and location' do
      values = [1, 2, 3, 4, 10]
      _(Statistics::Kurtosis.of(values.map{|v| v * 100 + 7})).must_be_close_to Statistics::Kurtosis.of(values)
    end

    it 'raises when the values are constant' do
      _(proc{Statistics::Kurtosis.of([7, 7, 7, 7])}).must_raise ArgumentError
    end

    it 'raises for a sample of fewer than four values' do
      _(proc{Statistics::Kurtosis.of([1, 2, 3], sample: true)}).must_raise ArgumentError
    end
  end
end
