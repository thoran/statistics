# Statistics/Key.rb
# Statistics::Key

# What reads the number from each item: a block, or key:, which is shorthand
# for the block {|item| item[key]}, so that items which answer [], such as
# hashes, arrays and Structs, can be measured by one of their values without
# a block. Given both, it raises, there being no telling which was meant.

module Statistics
  module Key
    module_function

    def value_for(key, &block)
      raise ArgumentError, 'key: cannot be combined with a block' unless key.nil? || block.nil?
      key.nil? ? block : ->(item){item[key]}
    end

    def values(items, key, &block)
      reader = value_for(key, &block)
      reader ? items.map(&reader) : items
    end
  end
end
