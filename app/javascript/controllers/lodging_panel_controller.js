import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content"]

  contentTargetConnected(content) {
    const { rowId, title } = content.dataset
    this.element.dataset.open = String(!!rowId)
    document.title = title
    this.element.querySelector(".lodging-row[aria-current]")?.removeAttribute("aria-current")
    if (rowId) document.getElementById(rowId)?.setAttribute("aria-current", "page")
    content.parentElement.scrollTop = 0
  }

  async beforeRender(event) {
    if (event.detail.newFrame.querySelector("[data-row-id]")) return

    // 閉じるときだけ、パネルが画面外に戻るまで現在の内容を残す。
    event.preventDefault()
    this.element.dataset.open = "false"
    const transitions = event.target.getAnimations()
    await Promise.allSettled(transitions.map(transition => transition.finished))
    event.detail.resume()
  }
}
