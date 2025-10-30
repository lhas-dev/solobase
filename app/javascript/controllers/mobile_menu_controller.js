import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="mobile-menu"
export default class extends Controller {
  static targets = ["menu", "menuIcon", "closeIcon"]

  toggle() {
    this.menuTarget.classList.toggle("hidden")
    this.menuIconTarget.classList.toggle("hidden")
    this.closeIconTarget.classList.toggle("hidden")

    // Update aria-expanded attribute
    const isExpanded = !this.menuTarget.classList.contains("hidden")
    this.element.querySelector("#mobile-menu-button").setAttribute("aria-expanded", isExpanded)
  }

  close() {
    if (!this.menuTarget.classList.contains("hidden")) {
      this.toggle()
    }
  }
}
