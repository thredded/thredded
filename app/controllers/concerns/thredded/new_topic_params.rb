# frozen_string_literal: true

module Thredded
  # @api private
  module NewTopicParams
    protected

    def new_topic_params
      params
        .fetch(:topic, {})
        .permit(:title, :locked, :sticky, :content, category_ids: [])
        .tap { |topic_params| drop_moderator_only_topic_params!(topic_params) }
        .merge(
          messageboard: messageboard,
          user: thredded_current_user,
        )
    end

    # Removes the attributes that only moderators can set, unless the current user
    # can moderate all the given messageboards (the current messageboard by default).
    def drop_moderator_only_topic_params!(topic_params, messageboards: [messageboard])
      topic_params.extract!(:locked, :sticky) unless messageboards.all? { |board| policy(board).moderate? }
    end
  end
end
