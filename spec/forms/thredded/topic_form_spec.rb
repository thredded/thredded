# frozen_string_literal: true

require 'spec_helper'

module Thredded
  describe TopicForm do
    let(:user) { create(:user) }
    let(:messageboard) { create(:messageboard) }

    describe '#save' do
      it 'creates a topic with its first post' do
        form = TopicForm.new(user: user, messageboard: messageboard, title: 'A title', content: 'Some content')
        expect { expect(form.save).to be(true) }
          .to change(Topic, :count).by(1).and change(Post, :count).by(1)
        expect(form.topic.reload.posts_count).to eq(1)
        expect(user.thredded_user_detail.reload).to have_attributes(topics_count: 1, posts_count: 1)
      end

      it 'does not save and promotes the errors of the topic and the post when they are invalid' do
        form = TopicForm.new(user: user, messageboard: messageboard, title: '', content: '')
        expect { expect(form.save).to be(false) }.not_to change(Topic, :count)
        expect(form.errors.attribute_names).to contain_exactly(:title, :content)
        expect(form.errors.full_messages).to include("Title can't be blank", "Content can't be blank")
      end
    end
  end
end
