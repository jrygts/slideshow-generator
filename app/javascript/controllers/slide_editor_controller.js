import { Controller } from "@hotwired/stimulus"

const PRESET_CLASSES = {
  dark_gradient: "bg-gradient-to-br from-slate-900 via-slate-800 to-slate-950 text-white",
  neon_cyberpunk: "bg-gradient-to-br from-slate-950 via-indigo-950 to-fuchsia-950 text-white",
  warm_paper: "bg-gradient-to-br from-amber-50 via-orange-50 to-rose-100 text-stone-900",
  vibrant_energy: "bg-gradient-to-br from-rose-500 via-orange-500 to-yellow-400 text-white",
  minimal_light: "bg-white text-slate-900"
}

export default class extends Controller {
  static targets = [
    "slidesData", "title", "bullets", "visualPreset", "visualDirection",
    "preview", "previewTitle", "previewBullets", "deckTitle", "caption",
    "saveStatus", "slideTab"
  ]

  static values = {
    slideshowId: Number,
    saveUrl: String,
    activeIndex: { type: Number, default: 0 }
  }

  connect() {
    this.slides = JSON.parse(this.slidesDataTarget.textContent)
    this.saveTimer = null
  }

  selectSlide(event) {
    this.persistCurrentSlide()
    this.activeIndexValue = event.params.index
    this.loadSlide(this.activeIndexValue)
    this.updateTabs()
  }

  updateField() {
    this.persistCurrentSlide()
    this.renderPreview()
  }

  scheduleSave() {
    this.saveStatusTarget.textContent = "Saving..."
    clearTimeout(this.saveTimer)
    this.saveTimer = setTimeout(() => this.save(), 600)
  }

  persistCurrentSlide() {
    const slide = this.slides[this.activeIndexValue]
    if (!slide) return

    slide.title = this.titleTarget.value
    slide.bullets = this.bulletsTarget.value
      .split("\n")
      .map((line) => line.trim())
      .filter(Boolean)
    slide.visual_preset = this.visualPresetTarget.value
    slide.visual_direction = this.visualDirectionTarget.value
  }

  loadSlide(index) {
    const slide = this.slides[index]
    if (!slide) return

    this.titleTarget.value = slide.title || ""
    this.bulletsTarget.value = (slide.bullets || []).join("\n")
    this.visualPresetTarget.value = slide.visual_preset || "dark_gradient"
    this.visualDirectionTarget.value = slide.visual_direction || ""
    this.renderPreview()
  }

  renderPreview() {
    const slide = this.slides[this.activeIndexValue]
    if (!slide) return

    this.previewTitleTarget.textContent = slide.title || ""
    this.previewBulletsTarget.innerHTML = (slide.bullets || [])
      .map((bullet) => `<li class="flex gap-2"><span class="opacity-60">•</span><span>${this.escapeHtml(bullet)}</span></li>`)
      .join("")

    const preset = slide.visual_preset || "dark_gradient"
    Object.values(PRESET_CLASSES).forEach((cls) => {
      cls.split(" ").forEach((c) => this.previewTarget.classList.remove(c))
    })
    ;(PRESET_CLASSES[preset] || PRESET_CLASSES.dark_gradient).split(" ").forEach((c) => {
      this.previewTarget.classList.add(c)
    })
  }

  updateTabs() {
    this.slideTabTargets.forEach((tab, i) => {
      const active = i === this.activeIndexValue
      tab.classList.toggle("bg-violet-600/30", active)
      tab.classList.toggle("text-violet-100", active)
      tab.classList.toggle("ring-1", active)
      tab.classList.toggle("ring-violet-500/50", active)
      tab.classList.toggle("text-slate-400", !active)
    })
  }

  async save() {
    this.persistCurrentSlide()

    const body = {
      slideshow: {
        title: this.deckTitleTarget.value,
        suggested_caption: this.captionTarget.value,
        slides_json: this.slides
      }
    }

    const csrf = document.querySelector("meta[name='csrf-token']")?.content

    try {
      const response = await fetch(this.saveUrlValue, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          "X-CSRF-Token": csrf
        },
        body: JSON.stringify(body),
        credentials: "same-origin"
      })

      if (response.ok) {
        this.saveStatusTarget.textContent = "Saved"
        this.slidesDataTarget.textContent = JSON.stringify(this.slides)
      } else {
        this.saveStatusTarget.textContent = "Save failed"
      }
    } catch {
      this.saveStatusTarget.textContent = "Save failed"
    }
  }

  escapeHtml(text) {
    return text
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
  }
}