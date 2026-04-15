import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { subscribeUrl: String, vapidKey: String }

  connect() {
    // Só solicita permissão uma vez
    if (localStorage.getItem('push_asked')) return
    if (!('serviceWorker' in navigator) || !('PushManager' in window)) return

    // Aguarda 3 segundos após o login para não ser intrusivo
    setTimeout(() => this.requestPermission(), 3000)
  }

  async requestPermission() {
    try {
      const permission = await Notification.requestPermission()
      localStorage.setItem('push_asked', '1')

      if (permission !== 'granted') return

      await this.registerServiceWorker()
    } catch (e) {
      console.warn('[PushPermission] Erro ao solicitar permissão:', e)
    }
  }

  async registerServiceWorker() {
    const reg = await navigator.serviceWorker.register('/service_worker.js')
    await navigator.serviceWorker.ready

    const subscription = await reg.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: this.urlBase64ToUint8Array(this.vapidKeyValue)
    })

    const data = subscription.toJSON()
    await fetch(this.subscribeUrlValue, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.content
      },
      body: JSON.stringify({
        endpoint: data.endpoint,
        keys: { p256dh: data.keys.p256dh, auth: data.keys.auth }
      })
    })
  }

  urlBase64ToUint8Array(base64String) {
    const padding = '='.repeat((4 - base64String.length % 4) % 4)
    const base64  = (base64String + padding).replace(/-/g, '+').replace(/_/g, '/')
    const raw     = window.atob(base64)
    return Uint8Array.from([...raw].map(c => c.charCodeAt(0)))
  }
}
