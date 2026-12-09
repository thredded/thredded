# frozen_string_literal: true

require 'spec_helper'

# These need a real browser: rack_test follows `data-method` links by itself, whether or not any javascript would.
RSpec.feature 'Signing out', :js do
  let(:user) { PageObject::User.new(create(:user, name: 'joe', email: 'joe@example.com')) }

  it 'via the sign out link' do
    user.log_in
    expect(page).to have_content('Sign out')
    click_on 'Sign out'
    expect(page).to have_content('Signed out.')
    expect(page).to have_link('Sign in')
  end

  context 'using the standalone layout' do
    around do |example|
      Thredded.layout = 'thredded/application'
      example.run
      Thredded.layout = 'application'
    end

    it 'via the sign out button' do
      user.log_in
      visit '/thredded'
      click_on 'Sign Out'
      expect(page).to have_content('Sign In / Register')
    end
  end
end
