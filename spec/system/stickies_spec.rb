# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sticky posts', :inline_jobs, :js, :streaming do
  include ProfileStories

  let(:email)               { 'test@example.com' }
  let(:password)            { 'password' }
  let(:confirmed_at)        { Time.zone.now }
  let(:finished_onboarding) { true }
  let!(:other_account)      { Fabricate(:account, username: 'alice') }
  let!(:target_status)      { Fabricate(:status, account: other_account, text: 'Hello from Alice', visibility: :public) }

  before do
    Setting.local_live_feed_access = 'public'
    as_a_logged_in_user
    bob.update!(role: UserRole.find_by!(name: 'Moderator'))
    page.refresh
  end

  it 'toggles stickiness from off to on' do
    ignore_js_error(/Failed to load resource/)

    visit '/public/local'

    within(first('article[data-id]')) do
      click_on frontend_translations('status.more')
    end
    click_on 'Make this post globally sticky'

    expect(page).to have_css('article.status--sticky', text: 'Hello from Alice')

    # wait for the menu to auto-close
    expect(page).to have_no_css('[role="menu"]')

    within(first('article[data-id]')) do
      click_on frontend_translations('status.more')
    end
    expect(page).to have_button('Unsticky this post')

    expect(Sticky.exists?(status_id: target_status.id)).to be true
  end

  it 'toggles stickiness from on to off' do
    Sticky.create!(status: target_status)

    ignore_js_error(/Failed to load resource/)

    visit '/public/local'

    expect(page).to have_css('article.status--sticky', text: 'Hello from Alice')

    within(first('article[data-id]')) do
      click_on frontend_translations('status.more')
    end
    click_on 'Unsticky this post'

    expect(page).to have_no_css('article.status--sticky')

    # wait for the menu to auto-close
    expect(page).to have_no_css('[role="menu"]')

    within(first('article[data-id]')) do
      click_on frontend_translations('status.more')
    end
    expect(page).to have_button('Make this post globally sticky')

    expect(Sticky.exists?(status_id: target_status.id)).to be false
  end
end
