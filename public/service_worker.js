// Service Worker para Web Push Notifications — Equipe Fred CRM
const CACHE_NAME = 'equipe-fred-v1'

// Instalação: cache de assets essenciais
self.addEventListener('install', (event) => {
  self.skipWaiting()
})

self.addEventListener('activate', (event) => {
  event.waitUntil(clients.claim())
})

// Recebe push notification
self.addEventListener('push', (event) => {
  if (!event.data) return

  let data = {}
  try {
    data = event.data.json()
  } catch {
    data = { title: 'Equipe Fred', body: event.data.text() }
  }

  const options = {
    body:    data.body || 'Nova notificação',
    icon:    data.icon || '/icon.png',
    badge:   data.badge || '/badge.png',
    data:    { url: data.url || '/webapp/leads' },
    actions: [{ action: 'open', title: 'Abrir' }],
    vibrate: [200, 100, 200]
  }

  event.waitUntil(
    self.registration.showNotification(data.title || 'Equipe Fred', options)
  )
})

// Clique na notificação — abre a URL
self.addEventListener('notificationclick', (event) => {
  event.notification.close()
  const url = event.notification.data?.url || '/webapp/leads'

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then((clientList) => {
      for (const client of clientList) {
        if (client.url.includes('/webapp') && 'focus' in client) {
          return client.navigate(url).then(() => client.focus())
        }
      }
      return clients.openWindow(url)
    })
  )
})
