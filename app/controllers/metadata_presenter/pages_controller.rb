module MetadataPresenter
  class PagesController < EngineController
    before_action :set_caching_header

    def show
      @user_data = load_user_data # method signature

      @page ||= service.find_page_by_url(request.env['PATH_INFO'])
      if @page
        load_autocomplete_items
        load_page_content

        @page_answers = PageAnswers.new(@page, @user_data)
        render template: @page.template
      else
        not_found
      end
    end

    def pages_presenters
      PageAnswersPresenter.grouped_by_page(
        view: view_context,
        pages: pages_on_path,
        answers: @user_data
      )
    end
    helper_method :pages_presenters

    def form_page_title
      PageTitlePresenter.new(@page, service).form_page_title
    end
    helper_method :form_page_title

    def conditional_components_present?
      @page.conditional_components.any?
    end
    helper_method :conditional_components_present?

    private

    def pages_on_path
      TraversedPages.new(service, load_user_data, @page).all
    end
  end
end
