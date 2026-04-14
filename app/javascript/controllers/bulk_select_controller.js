import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "selectAll", "toolbar", "count"]

  toggleAll() {
    const checked = this.selectAllTarget.checked
    this.checkboxTargets.forEach(cb => { cb.checked = checked })
    this.updateToolbar()
  }

  updateToolbar() {
    const selected = this.checkboxTargets.filter(cb => cb.checked)
    if (this.hasToolbarTarget) {
      this.toolbarTarget.style.display = selected.length > 0 ? "flex" : "none"
    }
    if (this.hasCountTarget) {
      this.countTarget.textContent = `${selected.length} selecionado(s)`
    }
  }

  selectedIds() {
    return this.checkboxTargets
      .filter(cb => cb.checked)
      .map(cb => cb.value)
  }
}
