import { Controller } from "@hotwired/stimulus"
import html2canvas from "html2canvas"
import JSZip from "jszip"

const PRESET_CLASSES = {
  dark_gradient: "bg-gradient-to-br from-slate-900 via-slate-800 to-slate-950 text-white",
  neon_cyberpunk: "bg-gradient-to-br from-slate-950 via-indigo-950 to-fuchsia-950 text-white",
  warm_paper: "bg-gradient-to-br from-amber-50 via-orange-50 to-rose-100 text-stone-900",
  vibrant_energy: "bg-gradient-to-br from-rose-500 via-orange-500 to-yellow-400 text-white",
  minimal_light: "bg-white text-slate-900"
}

export default class extends Controller {
  static targets = ["preview", "caption", "exportContainer"]
  static values = { caption: String, title: String }

  async exportAll() {
    const editor = this.application.getControllerForElementAndIdentifier(this.element, "slide-editor")
    if (editor) {
      editor.persistCurrentSlide()
      await editor.save()
    }

    const slidesDataEl = this.element.querySelector("[data-slide-editor-target='slidesData']")
    const slides = JSON.parse(slidesDataEl.textContent)
    const zip = new JSZip()
    const captionText = this.captionTarget?.value || this.captionValue

    this.exportContainerTarget.innerHTML = ""

    for (let i = 0; i < slides.length; i++) {
      const slide = slides[i]
      const node = this.buildSlideNode(slide)
      this.exportContainerTarget.appendChild(node)

      const canvas = await html2canvas(node, {
        width: 1080,
        height: 1920,
        scale: 1,
        useCORS: true,
        backgroundColor: null
      })

      const blob = await new Promise((resolve) => canvas.toBlob(resolve, "image/png"))
      const filename = `${String(i + 1).padStart(2, "0")}.png`
      zip.file(filename, blob)
      node.remove()
    }

    zip.file("caption.txt", captionText || "")
    const zipBlob = await zip.generateAsync({ type: "blob" })
    this.downloadBlob(zipBlob, `${this.sanitizeFilename(this.titleValue)}-slidesmith.zip`)
  }

  buildSlideNode(slide) {
    const preset = slide.visual_preset || "dark_gradient"
    const classes = PRESET_CLASSES[preset] || PRESET_CLASSES.dark_gradient

    const node = document.createElement("div")
    node.style.cssText = "width:1080px;height:1920px;position:fixed;left:-9999px;top:0;"
    node.className = `flex flex-col justify-center px-20 py-24 ${classes}`

    const title = document.createElement("h1")
    title.className = "text-center text-7xl font-bold leading-tight"
    title.textContent = slide.title || ""
    node.appendChild(title)

    const list = document.createElement("ul")
    list.className = "mt-16 space-y-8 text-4xl leading-relaxed"
    ;(slide.bullets || []).forEach((bullet) => {
      const li = document.createElement("li")
      li.className = "flex gap-4"
      li.innerHTML = `<span class="opacity-60">•</span><span>${bullet}</span>`
      list.appendChild(li)
    })
    node.appendChild(list)

    return node
  }

  copyCaption() {
    const text = this.captionTarget?.value || this.captionValue
    navigator.clipboard.writeText(text)
  }

  downloadBlob(blob, filename) {
    const url = URL.createObjectURL(blob)
    const a = document.createElement("a")
    a.href = url
    a.download = filename
    a.click()
    URL.revokeObjectURL(url)
  }

  sanitizeFilename(name) {
    return (name || "slideshow").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "")
  }
}