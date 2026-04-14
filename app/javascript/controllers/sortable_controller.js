import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  connect() {
    // Load SortableJS from CDN dynamically if not available
    if (typeof Sortable === 'undefined') {
      const script = document.createElement('script')
      script.src = 'https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js'
      script.onload = () => this.initSortable()
      document.head.appendChild(script)
    } else {
      this.initSortable()
    }
  }

  initSortable() {
    this.sortable = Sortable.create(this.element, {
      handle: '[data-drag-handle], .drag-handle, span[style*="cursor:grab"]',
      animation: 150,
      ghostClass: 'sortable-ghost',
      onEnd: () => {} // Manual save via button
    })
  }

  save() {
    const items = this.element.querySelectorAll('[data-queue-id]')
    const order = Array.from(items).map((el, idx) => ({
      id: el.dataset.queueId,
      priority: idx + 1
    }))

    fetch(this.urlValue, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.content
      },
      body: JSON.stringify({ order })
    }).then(r => {
      if (r.ok) {
        const badge = document.getElementById('order-saved-badge')
        if (badge) {
          badge.style.display = 'inline-block'
          badge.style.background = '#2E7D4F'
          badge.style.color = '#fff'
          badge.style.padding = '4px 10px'
          badge.style.borderRadius = '12px'
          badge.style.fontSize = '12px'
          setTimeout(() => badge.style.display = 'none', 3000)
        }
      }
    })
  }
}
