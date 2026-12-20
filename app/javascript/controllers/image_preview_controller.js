import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["preview", "remove"]

  connect() {
    this.original = this.previewTarget.getAttribute("src")
  }

  show({ target }) {
    this.releasePreview()
    const file = target.files[0]
    if (file && target.accept.split(",").includes(file.type)) {
      this.previewUrl = URL.createObjectURL(file)
    }

    const url = this.previewUrl || this.original
    this.previewTarget.hidden = !url
    if (url) this.previewTarget.src = url
    if (this.hasRemoveTarget) {
      this.removeTarget.checked = false
      this.removeTarget.disabled = !!file
    }
  }

  disconnect() {
    this.releasePreview()
  }

  releasePreview() {
    if (this.previewUrl) URL.revokeObjectURL(this.previewUrl)
    this.previewUrl = null
  }
}
