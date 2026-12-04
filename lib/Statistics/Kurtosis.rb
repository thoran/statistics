# Statistics/Kurtosis.rb
# Statistics::Kurtosis

# The excess kurtosis, so that a normal distribution gives 0: the population
# kurtosis, m4 / m2 ** 2 - 3, from the second and fourth central moments; or,
# with sample: true, the bias-corrected sample excess kurtosis G2. A flatter
# peak with lighter tails than the normal gives a negative value, a sharper
# peak with heavier tails a positive one.

require_relative './Mean'
require_relative './Variance'

module Statistics
  module Kurtosis
    module_function

    def of(values, sample: false)
      floats = values.map(&:to_f)
      n = floats.size
      raise ArgumentError, 'Sample kurtosis wants at least four values' if sample && n < 4
      m2 = Variance.of(floats)
      raise ArgumentError, 'Values must not be constant' if m2 == 0
      mean = Mean.of(floats)
      m4 = floats.map{|v| (v - mean) ** 4}.sum / n
      g2 = m4 / m2 ** 2 - 3
      sample ? ((n + 1) * g2 + 6) * (n - 1) / ((n - 2) * (n - 3)) : g2
    end
  end
end
