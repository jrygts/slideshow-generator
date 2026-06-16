import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slideRange", "slideCount", "customTone"]

  updateSlideCount() {
    this.slideCountTarget.textContent = this.slideRangeTarget.value
  }

  selectPreset() {
    this.customToneTarget.classList.add("hidden")
  }

  selectCustom() {
    this.customToneTarget.classList.remove("hidden")
  }
}