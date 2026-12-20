import DialogController from "controllers/dialog_controller"

export default class extends DialogController {
  static targets = ["trigger"]

  dismiss(event) {
    if (event.target === this.dialogTarget || event.target.closest("a")) this.close()
  }

  resize() {
    if (this.dialogTarget.open && !this.triggerTarget.getClientRects().length) this.close()
  }
}
