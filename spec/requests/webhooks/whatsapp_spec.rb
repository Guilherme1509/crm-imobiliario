require "rails_helper"

RSpec.describe "Webhooks::Whatsapp", type: :request do
  let(:company) { create(:company) }
  let!(:whatsapp_config) do
    WhatsappConfig.create!(
      company: company,
      phone_number_id: "123456",
      access_token: "token123",
      business_account_id: "biz123",
      is_active: true
    )
  end

  describe "GET /webhooks/whatsapp (verify)" do
    it "returns hub.challenge when verify_token matches" do
      get "/webhooks/whatsapp", params: {
        "hub.mode"         => "subscribe",
        "hub.verify_token" => whatsapp_config.webhook_verify_token,
        "hub.challenge"    => "challenge_abc"
      }
      expect(response).to have_http_status(:ok)
      expect(response.body).to eq("challenge_abc")
    end

    it "returns 403 when verify_token does not match" do
      get "/webhooks/whatsapp", params: {
        "hub.mode"         => "subscribe",
        "hub.verify_token" => "wrong_token",
        "hub.challenge"    => "challenge_abc"
      }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /webhooks/whatsapp (receive)" do
    let(:payload) do
      {
        object: "whatsapp_business_account",
        entry: [{
          id: whatsapp_config.business_account_id,
          changes: [{
            value: {
              messaging_product: "whatsapp",
              metadata: { phone_number_id: whatsapp_config.phone_number_id },
              messages: [{
                id: "wamid.123",
                from: "5511999999999",
                type: "text",
                text: { body: "Olá, tenho interesse" },
                timestamp: Time.current.to_i.to_s
              }]
            },
            field: "messages"
          }]
        }]
      }
    end

    it "enqueues ProcessWhatsappWebhookJob and returns 200" do
      expect {
        post "/webhooks/whatsapp", params: payload, as: :json
      }.to have_enqueued_job(ProcessWhatsappWebhookJob)
      expect(response).to have_http_status(:ok)
    end
  end
end
