# frozen_string_literal: true

require 'spec_helper'

module Thredded
  describe PrivatePostsController do
    routes { Thredded::Engine.routes }

    let(:user) { create(:user) }
    let(:private_topic) { create(:private_topic, users: [user, other_user]) }
    let(:private_post) { create(:private_post, postable: private_topic) }
    let(:other_user) { create(:user) }

    before do
      allow(controller).to receive_messages(the_current_user: user)
    end

    context 'when anonymous and the post author was hard-deleted (user_id is nil)' do
      before do
        allow(controller).to receive_messages(the_current_user: nil)
        # Make the attacked post a reply, so that `destroy?` is not short-circuited
        # by the first-post-in-topic rule.
        create(:private_post, postable: private_topic, user: user, created_at: 1.hour.ago)
        private_post.update_columns(user_id: nil)
      end

      let(:topic_and_post_params) { { private_topic_id: private_topic.slug, id: private_post.id } }

      it 'GET edit does not disclose the post' do
        get :edit, params: topic_and_post_params
        expect(response).to have_http_status(:forbidden)
        expect(response.body).not_to include(private_post.content)
      end

      it 'PATCH update does not change the post' do
        expect do
          patch :update, params: topic_and_post_params.merge(post: { content: 'rewritten by attacker' })
        end.not_to(change { private_post.reload.content })
        expect(response).to have_http_status(:forbidden)
      end

      it 'DELETE destroy does not delete the post' do
        expect do
          delete :destroy, params: topic_and_post_params
        end.not_to change(Thredded::PrivatePost, :count)
        expect(response).to have_http_status(:forbidden)
      end
    end

    describe 'POST mark_as_read' do
      subject(:do_post_request) { post :mark_as_read, params: { id: private_post.id } }

      it 'marks as read' do
        expect(UserPrivateTopicReadState).to receive(:touch!).with(user.id, private_post)
        do_post_request
      end

      context 'json format' do
        subject(:do_post_request) do
          post :mark_as_read, params: { id: private_post.id, format: :json }
        end

        it 'returns changed status' do
          expect(UserPrivateTopicReadState).to receive(:touch!).with(user.id, private_post)
          do_post_request
          expect(response.parsed_body).to include('read' => true)
        end
      end
    end

    describe 'POST mark_as_unread' do
      subject(:do_post_request) do
        post :mark_as_unread, params: { id: private_post.id }
      end

      it 'marks as unread' do
        UserPrivateTopicReadState.touch!(user.id, private_post)
        expect { do_post_request }.to change(UserPrivateTopicReadState, :count).by(-1)
      end

      context 'json format' do
        subject(:do_post_request) do
          post :mark_as_unread, params: { id: private_post.id, format: :json }
        end

        it 'returns changed status' do
          do_post_request
          expect(response.parsed_body).to include('read' => false)
        end
      end
    end
  end
end
