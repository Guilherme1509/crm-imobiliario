import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { moveUrl: String }

  connect() {
    this.initSortable()
  }

  initSortable() {
    const columns = this.element.querySelectorAll('.kanban-body')
    const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content

    columns.forEach(column => {
      if (typeof Sortable === 'undefined') return

      Sortable.create(column, {
        group: 'kanban',
        animation: 150,
        ghostClass: 'sortable-ghost',
        dragClass: 'sortable-drag',
        onEnd: (evt) => {
          const leadId   = evt.item.dataset.leadId
          const newStage = evt.to.dataset.stage

          if (!leadId || !newStage) return

          // PATCH /webapp/leads/:id/move_stage
          const url = this.moveUrlValue.replace(':id', leadId)
          fetch(url + '/move_stage', {
            method: 'PATCH',
            headers: {
              'Content-Type': 'application/json',
              'X-CSRF-Token': csrfToken,
              'Accept': 'application/json'
            },
            body: JSON.stringify({ stage: newStage })
          }).then(r => {
            if (!r.ok) {
              // Revert drag on failure
              evt.from.insertBefore(evt.item, evt.from.children[evt.oldIndex] || null)
            }
          }).catch(() => {
            evt.from.insertBefore(evt.item, evt.from.children[evt.oldIndex] || null)
          })
        }
      })
    })
  }
}
