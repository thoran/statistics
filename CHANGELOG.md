# CHANGELOG

## [0.10.0] - 20260923
## + LinearRegression

1. + lib/Statistics/LinearRegression.rb: slope, intercept, predict, residuals, r\_squared, standard\_error, to\_s
2. slope is Covariance.of(xs, ys) / Variance.of(xs); r\_squared is 1 - RSS/TSS, which is 1.0 for constant values of y
3. .new raises for sets of values of unequal size, for fewer than two points, and for identical values of x
4. standard\_error is nil for fewer than three points, there being no degrees of freedom left
5. ~ lib/statistics.rb: + require\_relative for LinearRegression
6. + test/Statistics/LinearRegression\_test.rb
7. ~ statistics.rb.gemspec: + LinearRegression in the description
8. ~ README.md: Document LinearRegression.
9. ~ lib/Statistics/VERSION.rb: /0.9.0/0.10.0/


## [0.9.0] - 20260923
## + Covariance, Correlation

1. + lib/Statistics/Covariance.rb (raises for sets of values of unequal size)
2. + lib/Statistics/Correlation.rb (Pearson's r; raises when a set of values is constant)
3. ~ lib/statistics.rb: + require\_relative for Covariance and Correlation
4. + test/Statistics/Covariance\_test.rb
5. + test/Statistics/Correlation\_test.rb
6. ~ statistics.rb.gemspec: + Covariance and Correlation in the description
7. ~ README.md: Document Covariance and Correlation.
8. ~ lib/Statistics/VERSION.rb: /0.8.0/0.9.0/


## [0.8.0] - 20260923
## + Mean, Variance

1. + lib/Statistics/Mean.rb
2. + lib/Statistics/Variance.rb (population by default, sample: for Bessel's correction)
3. ~ StandardDeviation.of: now Math.sqrt(Variance.of(values, sample: sample)), so the sum of squares lives in one place
4. ~ lib/statistics.rb: + require\_relative for Mean and Variance
5. + test/Statistics/Mean\_test.rb
6. + test/Statistics/Variance\_test.rb
7. ~ statistics.rb.gemspec: + Mean and Variance in the description
8. ~ README.md: Document Mean and Variance.
9. ~ lib/Statistics/VERSION.rb: /0.7.0/0.8.0/


## [0.7.0] - 20260515
## + cube\_root, freedman\_diaconis, scott, tuneable\_root, sturges bin width methods

1. + Bin::METHODS, Bin::DEFAULT\_METHOD, Bin::DEFAULT\_FACTOR
2. + Bin.cube\_root\_width, Bin.cube\_root\_count
3. + Bin.tuneable\_root\_width, Bin.tuneable\_root\_count
4. + Bin.freedman\_diaconis\_width, Bin.freedman\_diaconis\_count
5. + Bin.scott\_width, Bin.scott\_count
6. + Bin.sturges\_width, Bin.sturges\_count
7. ~ Bin.width, Bin.count, Bin.boundaries: + factor: keyword argument (parameter of :tuneable\_root, defaults to DEFAULT\_FACTOR)
8. + Bin.validate! (empty values, unknown method, non-positive factor)
9. ~ Bin.data\_range: now private
10. ~ Bin.rb: + require\_relative for IQR and StandardDeviation
11. ~ Histogram#initialize: + factor: keyword argument, forwarded to Bin.width
12. ~ test/Statistics/Bin\_test.rb: cases for new strategies, .count parity, validation
13. + test/Statistics/Histogram\_test.rb: factor passthrough case
14. ~ README.md: Document strategies; remove from Roadmap.
15. ~ lib/Statistics/VERSION.rb: /0.6.1/0.7.0/


## [0.6.1] - 20260513
## Statistics::Histogram::Bin --> Statistics::Bin

1. lib/Statistics/Histogram/Bin.rb --> lib/Statistics/Bin.rb
2. test/Statistics/Histogram/Bin\_test.rb --> test/Statistics/Bin\_test.rb
3. ~ lib/Statistics/Histogram.rb: /require\_relative './Histogram/Bin'/require\_relative './Bin'/
4. ~ lib/statistics.rb: + require\_relative './Statistics/Bin'
5. ~ .gitignore: Add standard contents.
6. ~ README.md: + Contributions section
7. ~ lib/Statistics/VERSION.rb: /0.6.0/0.6.1/


## [0.6.0] - 20260504
## + Percentile, StandardDeviation, IQR

1. + lib/Statistics/Percentile.rb
2. + lib/Statistics/StandardDeviation.rb
3. + lib/Statistics/IQR.rb
4. + test/Statistics/Percentile\_test.rb
5. + test/Statistics/StandardDeviation\_test.rb
6. + test/Statistics/IQR\_test.rb
7. - Gemfile: As there are no dependencies it isn't doing anything!
8. ~ statistics.rb.gemspec: dependencies=() also therefore not used.
9. /CHANGELOG/CHANGELOG.md/


## [0.5.0] - 20260503
## + Bin.bin\_for\_value, Bin split, gem scaffolding.

1. + Bin.bin\_for\_value (wraps index\_for\_value, now private)
2. ~ Histogram#allocate\_values: Use Bin.bin\_for\_value
3. ~ Bin split out to lib/Statistics/Histogram/Bin.rb
4. + lib/statistics.rb
5. + lib/Statistics/VERSION.rb
6. + statistics.rb.gemspec
7. + Gemfile
8. + Rakefile
9. + README.md
10. + LICENSE
11. + test/Statistics/Histogram\_test.rb
12. + test/Statistics/Histogram/Bin\_test.rb


## [0.4.0] - 20260502
## + Bin instances; consolidated class methods.

1. + Bin instances (count-tracking via increment, attr\_reader :interval)
2. ~ Bin.width: handles bin\_width, bin\_count, zero-range, and method selection
3. + Bin.boundaries (from 0.3.0)
4. + Bin.index\_for\_value (was Histogram#index\_for\_value)
5. + Bin.data\_range
6. ~ class << self for class methods with private boundary
7. ~ attr\_reader :count replaces hand-written method


## [0.3.0] - 20260417
## Hash-based bins; Bin as class-methods-only.

1. + Bin.boundaries class method
2. ~ initialize: delegates to Bin.width and Bin.boundaries
3. ~ Bin: hash-based bins (no Bin instances), Bin is class-methods-only
4. - index\_for\_value (inlined back into allocate\_values)
5. - determine\_bin\_width (replaced by Bin.width delegation)
6. - zero-range guard


## [0.2.0] - 20260417
## Swap storing values per bin for counting per bin; interval; zero-range guard.

1. ~ Bin: count-tracking via increment instead of storing values in array
2. ~ Bin: attr\_reader :interval instead of :range
3. + Bin#empty? checks @count == 0 instead of @values.empty?
4. + determine\_bin\_width: zero-range guard
5. + index\_for\_value extracted from allocate\_values


## [0.1.1] - 20260417
## + Statistics::Histogram#determine\_bin\_width

1. ~ initialize: extracted determine\_bin\_width from one-liner
2. /compute\_boundaries/calculate\_boundaries/


## [0.1.0] - 20260417
## + Statistics::Histogram::Bin

1. + Statistics::Histogram::Bin
2. ~ allocate\_values: creates Bin instances instead of hash entries


## [0.0.3] - 20260417
## + Statistics::Histogram

1. + lib/Statistics/Histogram.rb
2. - lib/BinWidth.rb
3. - notes.txt


## [0.0.2] - 20260416
## + BinWidth#cube\_root, BinWidth::METHODS, guard clauses

1. + cube\_root
2. + METHODS, DEFAULT\_METHOD, DEFAULT\_FACTOR
3. + Guard clauses for an unknown method and a non-positive factor
4. + notes.txt
5. /0.0.1/0.0.2/


## [0.0.1] - 20260416
## + BinWidth#tuneable_root

1. + tuneable\_root as the general form
2. ~ square\_root rewritten as range * n^(-1/2) form
3. /0.0.0/0.0.1/


## [0.0.0] - 20260416
## + BinWidth

1. + lib/BinWidth.rb
