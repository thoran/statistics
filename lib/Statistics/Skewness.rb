# Statistics/Skewness.rb
# Statistics::Skewness

# The population skewness, m3 / m2 ** 1.5, from the second and third central
# moments; or, with sample: true, the bias-corrected sample skewness G1. A
# symmetric set of values gives 0, a longer tail to the right a positive value.

require_relative './Mean'
require_relative './Variance'

module Statistics
  module Skewness
    module_function

    def of(values, sample: false)
      floats = values.map(&:to_f)
      n = floats.size
      raise ArgumentError, 'Sample skewness wants at least three values' if sample && n < 3
      m2 = Variance.of(floats)
      raise ArgumentError, 'Values must not be constant' if m2 == 0
      mean = Mean.of(floats)
      m3 = floats.map{|v| (v - mean) ** 3}.sum / n
      g1 = m3 / m2 ** 1.5
      sample ? g1 * Math.sqrt(n * (n - 1)) / (n - 2) : g1
    end
  end
end
