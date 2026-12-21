require 'test_helper'

class CancelTest < Minitest::Test
  def test_that_it_has_a_path
    refute_nil IletiMerkezi::Cancel::PATH
  end

  def test_confirm
    VCR.use_cassette('cancel') do
      response = IletiMerkezi::Cancel.new(100)
                                     .confirm
      assert response.to_h.key?(:status)
    end
  end
end
