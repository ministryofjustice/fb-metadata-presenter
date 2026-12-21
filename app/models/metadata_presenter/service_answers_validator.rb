module MetadataPresenter
  class ServiceAnswersValidator
    attr_reader :exit_page, :question_page

    def initialize(service:, user_data:)
      check_answers_page = service.pages.find { |page| page.type == 'page.checkanswers' }
      traversed_pages = TraversedPages.new(service, user_data, check_answers_page)
      pages = traversed_pages.all
      
      @exit_page = pages.find { |page| page.type == 'page.exit' }
      @question_page = traversed_pages.question_page_for_exit 
    end

    def valid?
      exit_page.nil?
    end

    def error_message
      I18n.t('presenter.errors.exit_page_in_route')
    end
  end
end
