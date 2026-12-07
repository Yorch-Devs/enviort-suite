import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="shipment-accordion"
export default class extends Controller {
  toggleCustomerInfo() {
    this.toggleSection("customer-angle-up", "customer-angle-down", "customer-info");
  }

  toggleRecipientInfo() {
    this.toggleSection("recipient-angle-up", "recipient-angle-down", "recipient-info");
  }

  togglePackagesInfo() {
    this.toggleSection("packages-angle-up", "packages-angle-down", "packages-info");
  }

  togglePaymentsInfo() {
    this.toggleSection("payments-angle-up", "payments-angle-down", "payments-info");
  }

  toggleSection(angleUpId, angleDownId, sectionId) {
    document
      .getElementById(angleUpId)
      .classList
      .toggle("hidden");
    document
      .getElementById(angleDownId)
      .classList
      .toggle("hidden");
    document
      .getElementById(sectionId)
      .classList
      .toggle("hidden");
  }
}
