import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="packages-status"
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
