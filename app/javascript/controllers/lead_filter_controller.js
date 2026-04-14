import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  connect() {
    // Submit on select change
    this.element.querySelectorAll("select").forEach(sel => {
      sel.addEventListener("change", () => this.submit())
    })
  }

  submit() {
    const form = this.hasFormTarget ? this.formTarget : this.element.closest("form")
    if (form) {
      const url = new URL(form.action || window.location.href)
      const data = new FormData(form)
      data.forEach((v, k) => { if (v) url.searchParams.set(k, v) })
      window.Turbo.visit(url.toString())
    }
  }

  reset() {
    window.Turbo.visit(window.location.pathname)
  }
}
