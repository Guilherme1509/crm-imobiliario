require "rails_helper"

RSpec.describe NotificationsChannel, type: :channel do
  let(:seller) { create(:seller) }

  before { stub_connection current_seller: seller }

  it "subscribes and streams for seller" do
    subscribe
    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(seller)
  end
end
