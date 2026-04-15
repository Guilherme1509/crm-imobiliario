# Configuração das chaves VAPID para Web Push Notifications
# Gere as chaves com: WebPush.generate_key_pair
# e adicione ao .env: VAPID_PUBLIC_KEY= e VAPID_PRIVATE_KEY=

if ENV["VAPID_PUBLIC_KEY"].present? && ENV["VAPID_PRIVATE_KEY"].present?
  WebPush.generate_key_pair rescue nil # Apenas valida se a gem está presente
end
