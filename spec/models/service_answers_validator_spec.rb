RSpec.describe MetadataPresenter::ServiceAnswersValidator do
  let(:user_data) do
    {
      'page-b_text_1' => 'some text',
      'page-c_text_1' => 'some more text',
      'page-d_radios_1' => 'Item 3', # to the exit page
      'page-i_text_1' => 'even more text'
    }
  end
  let(:service) do
    MetadataPresenter::Service.new(metadata_fixture(:branching_7)) # ends on exit page
    end
  let(:validator) { described_class.new(service:, user_data:) }
    
  describe "#valid?" do
    context "without an exit page" do
      let(:service) do
        MetadataPresenter::Service.new(metadata_fixture(:branching)) # no exit page
      end

      it 'returns true' do
        expect(validator.valid?).to be true
      end
    end

    context "with an exit page" do
      it 'returns false' do
        expect(validator.valid?).to be false
      end
    end
  end
end
