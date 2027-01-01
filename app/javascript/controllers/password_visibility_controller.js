import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "input", "toggle", "showIcon", "hideIcon" ]
  static values = { showLabel: String, hideLabel: String }

  toggle(event) {
    event.preventDefault()

    const reveal = this.inputTarget.type === "password"
    this.inputTarget.type = reveal ? "text" : "password"

    this.showIconTarget.classList.toggle("hidden", reveal)
    this.hideIconTarget.classList.toggle("hidden", !reveal)
    this.toggleTarget.setAttribute("aria-label", reveal ? this.hideLabelValue : this.showLabelValue)
    this.toggleTarget.setAttribute("aria-pressed", reveal.toString())
  }
}
