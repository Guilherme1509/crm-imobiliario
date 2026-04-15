class SendPushNotificationService
  def initialize(seller, title:, body:, url: nil, icon: "/icon.png")
    @seller = seller
    @title  = title
    @body   = body
    @url    = url
    @icon   = icon
  end

  def self.call(seller, **kwargs) = new(seller, **kwargs).call

  def call
    return unless vapid_configured?

    @seller.push_subscriptions.each do |sub|
      send_to_subscription(sub)
    end
  end

  private

  def vapid_configured?
    ENV["VAPID_PUBLIC_KEY"].present? && ENV["VAPID_PRIVATE_KEY"].present?
  end

  def payload
    {
      title:  @title,
      body:   @body,
      url:    @url || "/webapp/leads",
      icon:   @icon,
      badge:  "/badge.png"
    }.to_json
  end

  def send_to_subscription(sub)
    keys = sub.keys.is_a?(Hash) ? sub.keys : JSON.parse(sub.keys.to_s)

    WebPush.payload_send(
      message:  payload,
      endpoint: sub.endpoint,
      p256dh:   keys["p256dh"],
      auth:     keys["auth"],
      vapid: {
        subject:     ENV.fetch("VAPID_SUBJECT", "mailto:contato@equipefred.com.br"),
        public_key:  ENV["VAPID_PUBLIC_KEY"],
        private_key: ENV["VAPID_PRIVATE_KEY"]
      }
    )
  rescue WebPush::ExpiredSubscription, WebPush::InvalidSubscription
    # Remove subscriptions inválidas/expiradas
    sub.destroy
  rescue => e
    Rails.logger.error "[WebPush] Erro ao enviar para seller #{@seller.id}: #{e.message}"
  end
end
