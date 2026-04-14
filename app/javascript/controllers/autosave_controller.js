import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "status"]
  static values  = { url: String, param: String }

  connect() {
    this.timeout = null
  }

  save() {
    clearTimeout(this.timeout)
    this.showStatus("Salvando...")
    this.timeout = setTimeout(() => this.#doSave(), 3000)
  }

  async #doSave() {
    const token = document.querySelector('meta[name="csrf-token"]').content
    const body  = new URLSearchParams()
    const param = this.paramValue || "notes"
    body.append(`lead[${param}]`, this.fieldTarget.value)
    body.append("_method", "patch")

    try {
      const res = await fetch(this.urlValue, {
        method:  "POST",
        headers: { "X-CSRF-Token": token, "Accept": "application/json" },
        body
      })
      if (res.ok) this.showStatus("Salvo ✓")
    } catch {
      this.showStatus("Erro ao salvar")
    }
  }

  showStatus(msg) {
    if (this.hasStatusTarget) this.statusTarget.textContent = msg
  }
}
