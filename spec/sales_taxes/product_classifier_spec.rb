# frozen_string_literal: true

RSpec.describe SalesTaxes::ProductClassifier do
  subject(:classifier) { described_class.new }

  describe '#category_for' do
    {
      'book' => :book,
      '2 books' => :book,
      'chocolate bar' => :food,
      'imported box of chocolates' => :food,
      'packet of headache pills' => :medical,
      'bottle of vitamins' => :medical,
      'music CD' => :other,
      'imported bottle of perfume' => :other
    }.each do |name, category|
      it "classifies #{name.inspect} as #{category}" do
        expect(classifier.category_for(name)).to eq(category)
      end
    end

    it 'matches whole words only' do
      expect(classifier.category_for('bookmark holder')).to eq(:other)
    end

    it 'ignores the case of the name' do
      expect(classifier.category_for('Imported Chocolate')).to eq(:food)
    end
  end

  describe '#imported?' do
    it 'is true when the name says the product is imported' do
      expect(classifier).to be_imported('imported bottle of perfume')
    end

    it 'is false otherwise' do
      expect(classifier).not_to be_imported('bottle of perfume')
    end
  end
end
