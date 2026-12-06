# Statistics/Enumerable.rb
# Statistics::Enumerable

# Mixin form of the library. Including it into Enumerable (which is what
# require 'statistics-enumerable' does) gives every Array, Range, Set and
# Enumerable-including class the operations as methods. Including it into a
# single class of one's own is the way to have the methods without the patch.
#
# Each method delegates to the module-function, with self as the values, so
# that values.mean and Statistics::Mean.of(values) are the same call. Given a
# block, as sum is, the values are what the block gives for each item.

require_relative './Correlation'
require_relative './Covariance'
require_relative './Histogram'
require_relative './IQR'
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
    def mean(&block)
      Mean.of(block ? map(&block) : self)
    end

    def median(&block)
      Median.of(block ? map(&block) : self)
    end

    def variance(sample: false, &block)
      Variance.of(block ? map(&block) : self, sample: sample)
    end

    def standard_deviation(sample: false, &block)
      StandardDeviation.of(block ? map(&block) : self, sample: sample)
    end

    def skewness(sample: false, &block)
      Skewness.of(block ? map(&block) : self, sample: sample)
    end

    def kurtosis(sample: false, &block)
      Kurtosis.of(block ? map(&block) : self, sample: sample)
    end

    def percentile(p, &block)
      Percentile.of(block ? map(&block) : self, p)
    end

    def q25(&block)
      Percentile.q25(block ? map(&block) : self)
    end

    def q75(&block)
      Percentile.q75(block ? map(&block) : self)
    end

    def iqr(&block)
      IQR.of(block ? map(&block) : self)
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
