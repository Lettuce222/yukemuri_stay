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

  syncFilters() {
    // パネルの入力やスクロール位置を保ち、次の遷移先にだけ一覧の条件を反映する。
    const panel = this.contentTarget
    for (const link of panel.querySelectorAll("a[href]")) link.search = location.search
    for (const form of panel.querySelectorAll("form")) {
      const url = new URL(form.action)
      url.search = location.search
      form.action = url.href
    }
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
