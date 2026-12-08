RSpec.describe MetadataPresenter::PageTitlePresenter do
  describe 'page title helper' do
    subject(:presenter) { described_class.new(page, service) }

    let(:page) { double(MetadataPresenter::Page) }
    let(:components) { [] }
    let(:service) do
      double(MetadataPresenter::Service, service_name: 'Version Fixture')
    end

    before do
      next unless page

      allow(page).to receive(:components).and_return(components)
      allow(page).to receive(:heading).and_return('hello')
      allow(page).to receive(:title).and_return('title')
    end

    it 'shows the page title and service name in the title' do
      expect(presenter.form_page_title).to eq('title - Version Fixture - GOV.UK')
    end

    context 'when the title is nil' do
      it 'shows the page heading if present and service name in the title' do
        allow(page).to receive(:title).and_return(nil)
        expect(presenter.form_page_title).to eq('hello - Version Fixture - GOV.UK')
      end
    end

    context 'when there are components in the page' do
      context 'when the component has a label' do
        let(:components) { [{ 'label' => 'a label', 'legend' => 'a legend' }] }

        it 'uses the label in the title' do
          expect(presenter.form_page_title).to eq('a label - Version Fixture - GOV.UK')
        end
      end

      context 'when the component has no label' do
        let(:components) { [{ 'legend' => 'a legend' }] }

        it 'uses the legend in the title' do
          expect(presenter.form_page_title).to eq('a legend - Version Fixture - GOV.UK')
        end
      end

      context 'when the component has no label or title' do
        let(:components) { [{ 'content' => 'some content' }] }

        it 'uses the page title in the title' do
          expect(presenter.form_page_title).to eq('title - Version Fixture - GOV.UK')
        end

        it 'uses the page heading in the title' do
          allow(page).to receive(:title).and_return(nil)
          expect(presenter.form_page_title).to eq('hello - Version Fixture - GOV.UK')
        end
      end
    end

    context 'when no page' do
      let(:page) { nil }

      it 'shows the service name in the title' do
        expect(presenter.form_page_title).to eq('Version Fixture - GOV.UK')
      end
    end

    context 'when no page and no service name' do
      let(:page) { nil }
      let(:service) do
        double(MetadataPresenter::Service, service_name: nil)
      end

      it 'shows the default title' do
        expect(presenter.form_page_title).to eq('MoJ Forms')
      end
    end
  end
end
