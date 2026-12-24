module MetadataPresenter
  class PagesController < EngineController
    before_action :set_caching_header

    helper_method :pages_presenters, :show_save_and_return, :conditional_components_present?, :form_page_title, :exit_page_in_route?, :service_answers_validator, :exit_page_response

    def show
      @user_data = load_user_data # method signature

      @page ||= service.find_page_by_url(request.env['PATH_INFO'])
      if @page
        load_autocomplete_items
        load_page_content
        load_service_answers_validator if on_check_answers_page?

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

    def show_save_and_return
      @page.upload_components.none?
    end

    def answered_pages
      TraversedPages.new(service, load_user_data, @page).all
    end

    def conditional_components_present?
      @page.conditional_components.any?
    end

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

    def exit_page_in_route?
      return false if service_answers_validator.nil?

      !service_answers_validator.valid?
    end

    def exit_page_response(question_page)
      presenter = MetadataPresenter::PageAnswersPresenter.map(
        view: self,
        pages: [question_page],
        answers: @user_data
      )

      presenter.flatten.first&.answer
    end

    attr_reader :service_answers_validator

    private

    def on_check_answers_page?
      @page.type == 'page.checkanswers'
    end

    def load_service_answers_validator
      @service_answers_validator = ServiceAnswersValidator.new(
        service:,
        user_data: @user_data
      )
    end
  end
end
