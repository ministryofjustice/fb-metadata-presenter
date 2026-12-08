module MetadataPresenter
  class PageTitlePresenter
    def initialize(page, service)
      @page = page
      @service = service
    end

    def form_page_title
      if @page
        if @page.components.present?
          if first_component_label.present?
            "#{first_component_label} - #{service_name} - GOV.UK"
          elsif first_component_legend.present?
            "#{first_component_legend} - #{service_name} - GOV.UK"
          elsif page_title.present?
            "#{page_title} - #{service_name} - GOV.UK"
          elsif page_heading.present?
            "#{page_heading} - #{service_name} - GOV.UK"
          end
        elsif page_title.present?
          "#{page_title} - #{service_name} - GOV.UK"
        elsif page_heading.present?
          "#{page_heading} - #{service_name} - GOV.UK"
        end
      else
        @service.present? && service_name ? "#{service_name} - GOV.UK" : 'MoJ Forms'
      end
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
