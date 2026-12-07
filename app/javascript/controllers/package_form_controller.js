import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="package-form"
export default class extends Controller {
  static targets = ["priceInput"]

  fillPrice(event) {
    const selected = event.target.selectedOptions[0]
    const price = selected?.dataset.price
    if (!price) return

    this.priceInputTarget.value = price
  }
}
