# test/Statistics/Key_test.rb

require 'minitest/autorun'

require_relative '../../lib/Statistics/Key'

describe Statistics::Key do
  describe '.value_for' do
    it 'is nil given neither a key nor a block' do
      _(Statistics::Key.value_for(nil)).must_be_nil
    end

    it 'reads the key from an item' do
      _(Statistics::Key.value_for(:price).call({price: 3})).must_equal 3
    end

    it 'takes 0 and false as keys' do
      _(Statistics::Key.value_for(0).call([7, 8])).must_equal 7
      _(Statistics::Key.value_for(false).call({false => 9})).must_equal 9
    end

    it 'is the block given one' do
      _(Statistics::Key.value_for(nil){|item| item * 2}.call(4)).must_equal 8
    end

    it 'raises given both a key and a block' do
      _{Statistics::Key.value_for(:price){|item| item}}.must_raise ArgumentError
    end
  end

  describe '.values' do
    it 'is the items themselves given neither a key nor a block' do
      items = [1, 2, 3]
      _(Statistics::Key.values(items, nil)).must_be_same_as items
    end

    it 'reads the key from each item' do
      _(Statistics::Key.values([{price: 1}, {price: 2}], :price)).must_equal [1, 2]
    end

    it 'reads a member of each Struct' do
      sale = Struct.new(:price)
      _(Statistics::Key.values([sale.new(1), sale.new(2)], :price)).must_equal [1, 2]
    end

    it 'calls the block on each item' do
      _(Statistics::Key.values(%w{a bb ccc}, nil, &:size)).must_equal [1, 2, 3]
    end
  end
end
