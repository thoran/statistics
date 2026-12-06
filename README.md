# statistics.rb

A statistics library for Ruby.

## Installation

```
gem install statistics.rb
```

Or add to your Gemfile:

```ruby
gem 'statistics.rb'
```

## Usage

### Two surfaces

Every operation is a module-function taking the values as its first argument. An
opt-in file grafts the same operations onto `Enumerable` as methods:

```ruby
require 'statistics'             # the library: Statistics::Mean.of(values), nothing patched
require 'statistics-enumerable'  # opt in: Enumerable acquires mean, median, variance,
                                 # standard_deviation, skewness, kurtosis, percentile,
                                 # q25, q75, iqr, covariance, correlation,
                                 # linear_regression, histogram
```

The second requires the first itself, so it is a complete line and wants no
`require 'statistics'` above it. Every `Array`, `Range`, `Set` and
`Enumerable`-including class then has the methods:

```ruby
values = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

values.mean                               # => 5.5
values.median                             # => 5.5
(1..10).percentile(75)                    # => 7.75
values.standard_deviation(sample: true)   # => 3.0276503540974917
values.histogram(bin_count: 5)            # => #<Statistics::Histogram ...>
[1, 2, 3, 4, 5].correlation([2, 4, 5, 4, 5])  # => 0.7745966692414833
```

Each method delegates to the module-function with `self` as the values, so
`values.mean` and `Statistics::Mean.of(values)` are the same call.

The patch wants Ruby 3.0 or later, since that is where `include` into a module
began propagating to the classes which already include it. The mixin itself,
included directly into a class, has no such requirement.

A program which would rather not patch core includes the mixin into a class of
its own, which is all `statistics-enumerable` does, less the patch:

```ruby
require 'statistics'

class Series
  include Enumerable
  include Statistics::Enumerable

  def each(&block)
    @values.each(&block)
  end
end
```

#### Measuring values read from each item

The library measures numbers, and reading them out of the caller's items is
left to the caller. The methods which take one set of values (`mean`,
`median`, `variance`, `standard_deviation`, `skewness`, `kurtosis`,
`percentile`, `q25`, `q75`, `iqr` and `histogram`) take a block for it, as
`sum` does, and give the same result as mapping first:

```ruby
sales = [{price: 1.5, units: 4}, {price: 1.9, units: 2}, {price: 3.0, units: 7}]

sales.mean{|sale| sale[:price]}                      # => 2.1333333333333333
sales.variance(sample: true){|sale| sale[:units]}    # => 6.333333333333333
sales.map{|sale| sale[:price]}.mean                  # => 2.1333333333333333
```

Items which answer a method for the value, as a Struct or Data does, are
measured with the method's name as the block:

```ruby
Sale = Data.define(:price, :units)
sales = [Sale.new(price: 1.5, units: 4), Sale.new(price: 1.9, units: 2), Sale.new(price: 3.0, units: 7)]

sales.mean(&:price)                                  # => 2.1333333333333333
```

`covariance`, `correlation` and `linear_regression` take two sets of values.
In place of the other set, they take a block giving x and y for each item:

```ruby
sales.correlation{|sale| [sale.price, sale.units]}        # => 0.784407511397737
sales.map(&:price).correlation(sales.map(&:units))       # => 0.784407511397737
puts sales.linear_regression{|sale| [sale.price, sale.units]}
# y = 2.5414x - 1.0884 (r² = 0.6153)
```

Given both the other set and a block, they raise an `ArgumentError`.

A collection which can hand over one of its columns more cheaply than item by
item is quicker asked for the column, then measured.

A class of one's own which wants a shorthand of its own, such as a key, adds it
over the mixin's method:

```ruby
class Sales
  include Enumerable
  include Statistics::Enumerable

  def mean(key: nil, &block)
    key ? super(){|sale| sale[key]} : super(&block)
  end
end
```

### Histogram

Create a histogram from an array of numeric values:

```ruby
require 'statistics'

values = [1.2, 3.4, 5.6, 7.8, 2.3, 4.5, 6.7, 8.9, 3.2, 5.4]

h = Statistics::Histogram.new(values)
puts h
```

Output:

```
    1.20...3.63  |   3 | ****************************************
    3.63...6.07  |   3 | ****************************************
    6.07...8.50  |   2 | ***************************
    8.50...10.93 |   1 | *************
```

#### Automatic bin width

By default, bin width is calculated using the square root rule: `data_range / sqrt(n)`.

Other strategies are available via the `method:` option:

```ruby
h = Statistics::Histogram.new(values, method: :square_root)       # default
h = Statistics::Histogram.new(values, method: :cube_root)
h = Statistics::Histogram.new(values, method: :freedman_diaconis)
h = Statistics::Histogram.new(values, method: :scott)
h = Statistics::Histogram.new(values, method: :sturges)
```

The `tuneable_root` method takes a `factor` (default `2.0`, equivalent to `square_root`):

```ruby
h = Statistics::Histogram.new(values, method: :tuneable_root, factor: 4.0)
Statistics::Bin.width(values, method: :tuneable_root, factor: 4.0)
```

#### Manual bin width

```ruby
h = Statistics::Histogram.new(values, bin_width: 2.0)
```

#### Manual bin count

```ruby
h = Statistics::Histogram.new(values, bin_count: 5)
```

#### Aligning the boundaries

By default the first boundary is the smallest value, so the bins seldom land on
round numbers. `anchor:` puts every boundary a whole number of bin widths from
the anchor instead, starting at the first such boundary at or below the
smallest value:

```ruby
values = [1.01, 2.5, 3.9, 4.2, 9.7]

Statistics::Histogram.new(values, bin_width: 2.0).boundaries
# => [1.01, 3.01, 5.01, 7.01, 9.01, 11.01]
Statistics::Histogram.new(values, bin_width: 2.0, anchor: 0).boundaries
# => [0.0, 2.0, 4.0, 6.0, 8.0, 10.0]
```

The anchor need not lie within the values; any number which a boundary should
fall on will do.

The width is chosen first, by `bin_width:`, `bin_count:` or `method:`, just as
without an anchor, and the anchor then only decides where the bins sit. So
`bin_count:` sets the width to the range of the values divided by the count,
and the aligned bins may number one more than asked for, the shifted grid
needing a further bin to reach the largest value. Choosing a width which
covered the values in exactly that many aligned bins would mean a different
width for every anchor, which is not what is asked for by fixing the count.
Round boundaries want a round width, so `anchor:` is most use with
`bin_width:`.

#### Setting the boundaries

`boundaries:` takes the boundaries themselves, in ascending order, for bins of
uneven width:

```ruby
h = Statistics::Histogram.new([0.5, 1, 1.5, 2, 2.9, 4, 7, 12, 60], boundaries: [1, 2, 3, 5, 10, 20, 50])
h.bins.map(&:count)  # => [2, 2, 1, 1, 1, 0]
h.excluded           # => 2
```

Each bin includes its lower boundary and not its upper, as with even bins, so
a value below the first boundary, or at or above the last, falls in no bin.
Such values are left out rather than raising, and `excluded` says how many
there were; it is always 0 for even bins, which are made to cover every value.
`Float::INFINITY` as the last boundary leaves the top bin open, and
`-Float::INFINITY` as the first does the same for the bottom bin.

The boundaries fix the bins entirely, so `boundaries:` cannot be combined with
`bin_width:`, `bin_count:`, `method:`, `factor:` or `anchor:`, and raises an
`ArgumentError` naming whichever were given with it.

#### Keeping what fell into each bin

A bin keeps only a count, unless `keep: true` is passed, when it also keeps
what fell into it, in ascending order, so that something can be worked out per
bin:

```ruby
h = Statistics::Histogram.new([1, 2, 3, 6, 7, 11], bin_width: 5.0, keep: true)
h.bins.map(&:items)  # => [[1, 2, 3], [6, 7], [11]]
```

Without `keep: true`, `items` is `nil`, and once built the histogram keeps only
its boundaries and a count per bin, however many values went into it. The
values are wanted in full only while it is being built, to sort them and to
choose the width.

#### Binning by a number derived from each item

Given a block, the histogram bins each item by the number the block returns,
as `sort_by` and `group_by` do, and a bin keeps the items themselves rather
than those numbers. With `keep: true`, the other attributes of the items can
then be summarised per bin:

```ruby
Sale = Struct.new(:price, :margin)
sales = [
  Sale.new(1.5, 0.1),
  Sale.new(1.9, 0.3),
  Sale.new(3.0, 0.2),
  Sale.new(5.0, 0.4),
  Sale.new(7.5, 0.6),
]

h = Statistics::Histogram.new(sales, bin_width: 1.0, anchor: 0, keep: true){|sale| Math.log2(sale.price)}
h.bins.reject(&:empty?).each do |bin|
  lower, upper = 2 ** bin.interval.begin, 2 ** bin.interval.end
  puts format('%g...%g  %d  %.2f', lower, upper, bin.count, Statistics::Mean.of(bin.items.map(&:margin)))
end
```

Output:

```
1...2  2  0.20
2...4  1  0.20
4...8  2  0.50
```

Binning the logarithms with a width of one and an anchor of 0 gives bands which
double in the original units. The same bands come from `Math.log(sale.price)`
with `bin_width: Math.log(2)`.

The block and `keep:` are separate, rather than a block implying `keep: true`,
so that items can be counted by a derived number without being kept. A block,
rather than a keyword taking a callable, since that is how `Enumerable` is told
what to sort, group or compare by. The mixin passes the block on:
`sales.histogram(bin_width: 1.0, anchor: 0, keep: true){|sale| Math.log2(sale.price)}`.

#### Querying the histogram

```ruby
h.bins          # => [#<Bin ...>, #<Bin ...>, ...]
h.boundaries    # => [1.2, 3.77, 6.34, ...]
h.bin_count     # => 4
h.mode          # => #<Bin interval=1.2...3.77 count=3>
h.excluded      # => 0, or how many values fell outside boundaries:

h.bins.first.interval  # => 1.2...3.77
h.bins.first.count     # => 3
h.bins.first.width     # => 2.57
h.bins.first.empty?    # => false
h.bins.first.items     # => nil, or what fell into the bin with keep: true
```

### Percentile

These methods employ linear interpolation. See Hyndman and Fan method 7.

```ruby
require 'statistics'

values = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

Statistics::Percentile.of(values, 75)   # => 7.75
Statistics::Percentile.q25(values)      # => 3.25
Statistics::Percentile.q75(values)      # => 7.75
```

### Mean

```ruby
Statistics::Mean.of(values)  # => 5.5
```

### Median

The 50th percentile, by the same linear interpolation:

```ruby
Statistics::Median.of(values)        # => 5.5
Statistics::Median.of([1, 2, 3, 4])  # => 2.5
```

### Variance

```ruby
Statistics::Variance.of(values)                # => population (default)
Statistics::Variance.of(values, sample: true)  # => sample (Bessel's correction)
```

### Standard Deviation

```ruby
Statistics::StandardDeviation.of(values)                # => population (default)
Statistics::StandardDeviation.of(values, sample: true)  # => sample (Bessel's correction)
```

### Skewness

How lopsided the values are about their mean: 0 where they are symmetric,
positive where the longer tail is to the right, negative where it is to the
left.

```ruby
Statistics::Skewness.of([1, 2, 3, 4, 10])                # => 1.1384199576606167, population (default)
Statistics::Skewness.of([1, 2, 3, 4, 10], sample: true)  # => 1.6970562748477143, sample (G1)
```

The population skewness is m3 / m2^1.5, from the second and third central
moments. `sample: true` gives the bias-corrected sample skewness G1, as
spreadsheets' `SKEW` does, and wants at least three values.

### Kurtosis

How the values are spread between the peak and the tails, as excess kurtosis,
so that a normal distribution gives 0: negative where the peak is flatter and
the tails lighter than the normal's, positive where the peak is sharper and the
tails heavier.

```ruby
Statistics::Kurtosis.of(values)                # => -1.2242424242424244, population (default)
Statistics::Kurtosis.of(values, sample: true)  # => -1.2000000000000004, sample (G2)
```

The population excess kurtosis is m4 / m2^2 - 3, from the second and fourth
central moments. `sample: true` gives the bias-corrected sample excess kurtosis
G2, as spreadsheets' `KURT` does, and wants at least four values. A uniform
spread, such as the values 1 to 10 above, tends to -1.2 as it grows.

Both raise an `ArgumentError` where the values are constant, there being no
spread for the moments to be measured against.

### Interquartile Range

```ruby
Statistics::IQR.of(values)  # => 4.5
```

### Covariance

```ruby
xs = [1, 2, 3, 4, 5]
ys = [2, 4, 5, 4, 5]

Statistics::Covariance.of(xs, ys)                # => 1.2, population (default)
Statistics::Covariance.of(xs, ys, sample: true)  # => 1.5, sample (Bessel's correction)
```

### Correlation

Pearson's product-moment correlation coefficient:

```ruby
Statistics::Correlation.of(xs, ys)  # => 0.7745966692414833
```

### Linear Regression

An ordinary least squares fit of `y = slope * x + intercept`:

```ruby
lr = Statistics::LinearRegression.new(xs, ys)

lr.slope           # => 0.6
lr.intercept       # => 2.2
lr.predict(6)      # => 5.8
lr.r_squared       # => 0.6, modulo floating point error
lr.residuals       # => [-0.8, 0.6, 1.0, -0.6, -0.2], modulo floating point error
lr.standard_error  # => 0.8944271909999159, nil for fewer than three points
puts lr            # => y = 0.6000x + 2.2000 (r² = 0.6000)
```

`.new` raises an `ArgumentError` when the two sets of values differ in size, when there
are fewer than two points, or when the values of x are all identical, which leaves the
slope undefined.

## Contributing

1. Fork it [https://github.com/thoran/statistics/fork](https://github.com/thoran/statistics/fork)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new pull request

## License

MIT
