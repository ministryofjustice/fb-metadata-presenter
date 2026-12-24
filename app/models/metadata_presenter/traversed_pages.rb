module MetadataPresenter
  class TraversedPages
    attr_reader :service, :user_data, :current_page

    def initialize(service, user_data, current_page = nil)
      @service = service
      @user_data = user_data
      @pages = [service.start_page]
      @current_page = current_page
    end

    delegate :last, to: :all

    def all
      @all ||= traversed_pages
    end

    def branch_to_exit
      all
      @branch_to_exit
    end

    def traversed_pages
      next_object = service.start_page

      service.flow.size.times do
        break if next_object.blank? || next_object.uuid == current_page&.uuid

        flow_object = service.flow_object(next_object.uuid)

        if flow_object.branch?
          next_object = evaluated_page(flow_object)
          @branch_to_exit = flow_object if next_object&.type == 'page.exit'
        else
          next_object = next_flow_object(flow_object.default_next)
        end

        @pages.push(next_object) if page_in_flow?(next_object)
      end

      @pages
    end

    def question_page_for_exit
      return nil if branch_to_exit.nil?

      question_page_uuid = branch_to_exit.metadata.dig('next', 'conditionals', 0, 'expressions', 0, 'page')
      service.find_page_by_uuid(question_page_uuid)
    end

    private

    def evaluated_page(flow_object)
      EvaluateBranchConditionals.new(
        service:,
        flow: flow_object,
        user_data:
      ).page
    end

    def next_flow_object(uuid)
      obj = service.flow_object(uuid)
      obj.branch? ? obj : service.find_page_by_uuid(uuid)
    end

    def page_in_flow?(obj)
      obj.is_a?(MetadataPresenter::Page) && obj.uuid != current_page&.uuid
    end
  end
end
