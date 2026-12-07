import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="shipment"
export default class extends Controller {
  searchCustomer() {
    document
      .getElementById('customer-new-section')
      .classList
      .add('hidden');
    document
      .getElementById('customer-search-section')
      .classList
      .remove('hidden');
  }

  createCustomer() {
    document
      .getElementById('customer-new-section')
      .classList
      .remove('hidden');
    document
      .getElementById('customer-search-section')
      .classList
      .add('hidden');
  }

  searchRecipient() {
    document
      .getElementById('recipient-new-section')
      .classList
      .add('hidden');
    document
      .getElementById('recipient-search-section')
      .classList
      .remove('hidden');
  }

  createRecipient() {
    document
      .getElementById('recipient-new-section')
      .classList
      .remove('hidden');
    document
      .getElementById('recipient-search-section')
      .classList
      .add('hidden');
  }
}
