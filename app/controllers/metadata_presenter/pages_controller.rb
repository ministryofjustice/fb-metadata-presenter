module MetadataPresenter
  class PagesController < EngineController
    before_action :set_caching_header

    def show
      @user_data = load_user_data # method signature

      @page ||= service.find_page_by_url(request.env['PATH_INFO'])
      if @page
        load_autocomplete_items
        load_page_content
        check_route_for_exit if check_answers_page?

        @page_answers = PageAnswers.new(@page, @user_data)
        render template: @page.template
      else
        not_found
      end
    end

    def pages_presenters
      PageAnswersPresenter.map(
        view: view_context,
        pages: answered_pages,
        answers: @user_data
      )
    end
    helper_method :pages_presenters

    def show_save_and_return
      @page.upload_components.none?
    end
    helper_method :show_save_and_return

    def answered_pages
      TraversedPages.new(service, load_user_data, @page).all
    end

    def conditional_components_present?
      @page.conditional_components.any?
    end
    helper_method :conditional_components_present?

    def form_page_title
      if @page
        if @page.components.present?
          if @page.components.first['label'].present?
            "#{@page.components.first['label']} - #{service.service_name} - GOV.UK"
          elsif @page.components.first['legend'].present?
            "#{@page.components.first['legend']} - #{service.service_name} - GOV.UK"
          elsif @page.title.present?
            "#{@page.title} - #{service.service_name} - GOV.UK"
          elsif @page.heading.present?
            "#{@page.heading} - #{service.service_name} - GOV.UK"
          end
        elsif @page.title.present?
          "#{@page.title} - #{service.service_name} - GOV.UK"
        elsif @page.heading.present?
          "#{@page.heading} - #{service.service_name} - GOV.UK"
        else
          service.present? && service.service_name ? "#{service.service_name} - GOV.UK" : 'MoJ Forms'
        end
      else
        service.present? && service.service_name ? "#{service.service_name} - GOV.UK" : 'MoJ Forms'
      end
    end
    helper_method :form_page_title

    def exit_page_in_route?
      return false if service_answers_validator.nil?

      !service_answers_validator.valid?
    end
    helper_method :exit_page_in_route?

    attr_reader :service_answers_validator
    helper_method :service_answers_validator

    private

    def check_answers_page?
      @page.type == 'page.checkanswers'
    end

    def check_route_for_exit
      @service_answers_validator = ServiceAnswersValidator.new(
        service:,
        user_data: @user_data
      )
    end
  end
end
