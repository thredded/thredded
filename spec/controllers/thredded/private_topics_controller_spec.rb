# frozen_string_literal: true

require 'spec_helper'

module Thredded
  describe PrivateTopicsController, type: :controller do
    routes { Thredded::Engine.routes }

    let(:user) { create(:user) }

    before { allow(controller).to receive_messages(thredded_current_user: user) }

    shared_examples 'private topic creation' do
      it 'creates one' do
        expect { do_create }.to change(PrivateTopic, :count)
      end

      it 'calls the notification command on create' do
        notifier = instance_double(NotifyPrivateTopicUsers)
        expect(NotifyPrivateTopicUsers).to receive(:new).with(an_instance_of(PrivatePost)).and_return(notifier)
        expect(notifier).to receive(:run)
        do_create
      end
    end

    describe 'create with user IDs' do
      subject(:do_create) do
        post :create, params: {
          private_topic: { content: 'blah', user_ids: [create(:user).id], title: 'titleasdfa' }
        }
      end

      include_examples 'private topic creation'
    end

    describe 'create with user names' do
      subject(:do_create) do
        post :create, params: {
          private_topic: { content: 'blah', user_names: create(:user).name, title: 'titleasdfa' }
        }
      end

      include_examples 'private topic creation'
    end

    describe 'create by a user blocked by moderation' do
      let(:user) { create(:user, :blocked) }

      subject(:do_create) do
        post :create, params: {
          private_topic: { content: 'blah', user_ids: [create(:user).id], title: 'titleasdfa' }
        }
      end

      it 'does not create the private topic' do
        expect { do_create }.not_to change(PrivateTopic, :count)
        expect(response).to have_http_status(:forbidden)
      end

      it 'does not notify anyone' do
        expect(NotifyPrivateTopicUsers).not_to receive(:new)
        do_create
      end
    end
  end
end
