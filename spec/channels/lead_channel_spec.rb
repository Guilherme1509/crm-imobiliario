require "rails_helper"

RSpec.describe LeadChannel, type: :channel do
  let(:seller) { create(:seller) }
  let(:lead)   { create(:lead, seller: seller) }

  before { stub_connection current_seller: seller }

  it "subscribes and streams for lead" do
    subscribe lead_id: lead.id
    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(lead)
  end
end
