import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static values = { leadId: Number }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "LeadChannel", lead_id: this.leadIdValue },
      { received: (data) => this.handleEvent(data) }
    )
  }

  disconnect() {
    this.subscription?.unsubscribe()
  }

  handleEvent(data) {
    switch (data.type) {
      case 'new_message':
        this.appendMessage(data.html)
        break
      case 'stage_changed':
        this.updateStageBadge(data.stage, data.stage_label)
        break
    }
  }

  appendMessage(html) {
    const container = document.getElementById(`messages_${this.leadIdValue}`)
    if (!container) return
    container.insertAdjacentHTML('beforeend', html)
    container.scrollTop = container.scrollHeight
  }

  updateStageBadge(stage, label) {
    const badge = document.getElementById('lead-stage-badge')
    if (badge) badge.textContent = label
  }
}
