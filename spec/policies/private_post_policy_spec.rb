# frozen_string_literal: true

require 'spec_helper'

module Thredded
  describe PrivatePostPolicy do
    subject(:policy) { described_class }

    permissions :update?, :destroy? do
      it 'denied to an anonymous user when the post author was hard-deleted (user_id is nil)' do
        topic = create(:private_topic, with_posts: 2)
        reply = topic.posts.order_oldest_first.last
        reply.update_columns(user_id: nil)
        expect(policy).not_to permit(NullUser.new, reply.reload)
      end
    end

    permissions :update? do
      it 'granted to the author of the post' do
        author = build_stubbed(:user)
        expect(policy).to permit(author, PrivatePost.new(user: author))
      end

      it 'denied to a user other than the author' do
        expect(policy).not_to permit(build_stubbed(:user), PrivatePost.new(user: build_stubbed(:user)))
      end
    end
  end
end
