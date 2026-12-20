import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["preview", "input", "remove", "notice", "button"]

  connect() {
    this.original = this.previewTarget.getAttribute("src")
    this.render()
  }

  show() {
    this.releasePreview()
    const file = this.inputTarget.files[0]
    if (file && this.inputTarget.accept.split(",").includes(file.type)) {
      this.previewUrl = URL.createObjectURL(file)
    }
    this.removeTarget.value = "0"
    this.render()
  }

  clear() {
    if (this.inputTarget.files.length) {
      this.inputTarget.value = ""
      this.releasePreview()
    } else {
      this.removeTarget.value = this.removeTarget.value === "1" ? "0" : "1"
    }
    this.render()
  }

  render() {
    const removing = this.removeTarget.value === "1"
    const url = this.previewUrl || this.original
    this.previewTarget.hidden = removing || !url
    if (url) this.previewTarget.src = url
    else this.previewTarget.removeAttribute("src")

    this.noticeTarget.hidden = !removing
    const selected = this.inputTarget.files.length > 0
    this.buttonTarget.hidden = !this.original && !selected
    this.buttonTarget.textContent = removing ? "削除を取り消す" : "画像を削除"
    if (selected) this.buttonTarget.textContent = "選択を解除"
  }

  // Turboの履歴に一時URLを残さない。
  restore({ target }) {
    if (this.previewUrl && target.contains(this.element)) this.clear()
  }

  disconnect() {
    this.releasePreview()
  }

  releasePreview() {
    if (this.previewUrl) URL.revokeObjectURL(this.previewUrl)
    this.previewUrl = null
  }
}
