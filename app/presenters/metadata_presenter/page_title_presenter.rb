module MetadataPresenter
  class PageTitlePresenter
    def initialize(page, service)
      @page = page
      @service = service
    end

    def form_page_title
      if @page
        title = if @page.components.present?
                  first_component_label.presence ||
                    first_component_legend.presence ||
                    page_title.presence ||
                    page_heading.presence
                else
                  page_title.presence || page_heading.presence
                end

        return "#{title} - #{service_name} - GOV.UK" if title.present?
      end

      @service.present? && service_name ? "#{service_name} - GOV.UK" : 'MoJ Forms'
    end

    private

    def first_component_label
      @page.components.first['label']
    end

    def first_component_legend
      @page.components.first['legend']
    end

    def service_name
      @service.service_name
    end

    def page_heading
      @page.heading
    end

    def page_title
      @page.title
    end
  end
end
