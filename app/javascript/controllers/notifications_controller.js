import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static values = { sellerId: Number }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "NotificationsChannel" },
      { received: (data) => this.handleNotification(data) }
    )
  }

  disconnect() {
    this.subscription?.unsubscribe()
  }

  handleNotification(data) {
    this.showToast(data)
    this.updateBadge(data)
  }

  showToast(data) {
    const toast = document.createElement('div')
    toast.style.cssText = `
      position: fixed; bottom: 24px; right: 24px; z-index: 9999;
      background: #3D1020; border: 1px solid #8B1A2F; border-radius: 10px;
      padding: 14px 18px; max-width: 340px; box-shadow: 0 8px 32px rgba(0,0,0,0.5);
      animation: slideIn 0.3s ease; cursor: pointer;
    `
    toast.innerHTML = `
      <div style="display:flex; align-items:flex-start; gap:12px;">
        <span style="font-size:20px; flex-shrink:0;">${data.icon || '🔔'}</span>
        <div style="flex:1;">
          <div style="color:#fff; font-weight:700; font-size:14px; margin-bottom:4px;">${data.title || 'Notificação'}</div>
          <div style="color:#D4A0AC; font-size:12px; line-height:1.4;">${data.body || ''}</div>
          ${data.url ? `<a href="${data.url}" style="color:#C4566A; font-size:12px; text-decoration:none; margin-top:6px; display:block;">Ver detalhes →</a>` : ''}
        </div>
        <button onclick="this.closest('div[style]').remove()" style="background:none; border:none; color:#8A5060; cursor:pointer; padding:0; font-size:16px;">×</button>
      </div>
    `

    if (!document.getElementById('toast-animation-style')) {
      const style = document.createElement('style')
      style.id = 'toast-animation-style'
      style.textContent = '@keyframes slideIn { from { transform: translateX(120%); opacity:0; } to { transform: translateX(0); opacity:1; } }'
      document.head.appendChild(style)
    }

    document.body.appendChild(toast)
    if (data.url) toast.addEventListener('click', (e) => { if (e.target.tagName !== 'BUTTON') window.location.href = data.url })
    setTimeout(() => toast.remove(), 5000)
  }

  updateBadge(data) {
    const badge = document.getElementById('notification-badge')
    if (!badge) return
    const current = parseInt(badge.textContent) || 0
    badge.textContent = current + 1
    badge.style.display = 'inline-block'
  }
}
