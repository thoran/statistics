# Statistics/Enumerable.rb
# Statistics::Enumerable

# Mixin form of the library. Including it into Enumerable (which is what
# require 'statistics-enumerable' does) gives every Array, Range, Set and
# Enumerable-including class the operations as methods. Including it into a
# single class of one's own is the way to have the methods without the patch.
#
# Each method delegates to the module-function, with self as the values, so
# that values.mean and Statistics::Mean.of(values) are the same call. The
# methods which take one set of values also take a block, or key:, saying
# which number to read from each item, as in sales.mean(key: :price).

require_relative './Correlation'
require_relative './Covariance'
require_relative './Histogram'
require_relative './IQR'
require_relative './Key'
require_relative './Kurtosis'
require_relative './LinearRegression'
require_relative './Mean'
require_relative './Median'
require_relative './Percentile'
require_relative './Skewness'
require_relative './StandardDeviation'
require_relative './Variance'

module Statistics
  module Enumerable
    def mean(key: nil, &block)
      Mean.of(Key.values(self, key, &block))
    end

    def median(key: nil, &block)
      Median.of(Key.values(self, key, &block))
    end

    def variance(sample: false, key: nil, &block)
      Variance.of(Key.values(self, key, &block), sample: sample)
    end

    def standard_deviation(sample: false, key: nil, &block)
      StandardDeviation.of(Key.values(self, key, &block), sample: sample)
    end

    def skewness(sample: false, key: nil, &block)
      Skewness.of(Key.values(self, key, &block), sample: sample)
    end

    def kurtosis(sample: false, key: nil, &block)
      Kurtosis.of(Key.values(self, key, &block), sample: sample)
    end

    def percentile(p, key: nil, &block)
      Percentile.of(Key.values(self, key, &block), p)
    end

    def q25(key: nil, &block)
      Percentile.q25(Key.values(self, key, &block))
    end

    def q75(key: nil, &block)
      Percentile.q75(Key.values(self, key, &block))
    end

    def iqr(key: nil, &block)
      IQR.of(Key.values(self, key, &block))
    end

    def covariance(others, sample: false)
      Covariance.of(self, others, sample: sample)
    end

    def correlation(others)
      Correlation.of(self, others)
    end

    def linear_regression(others)
      LinearRegression.new(self, others)
    end

    def histogram(**options, &value_for)
      Histogram.new(self, **options, &value_for)
    end
  end
end
