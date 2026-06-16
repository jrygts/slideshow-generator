import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  connect() {
    this.timer = setInterval(() => this.poll(), 2000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  async poll() {
    const response = await fetch(this.urlValue, {
      headers: { Accept: "text/html" },
      credentials: "same-origin"
    })

    if (response.redirected || response.url !== this.urlValue) {
      window.location.href = response.url
    }
  }
}