import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="navbar"
export default class extends Controller {
  toggleMenu() {
    document
      .getElementById('mobile-menu')
      .classList
      .toggle('hidden');
  }
}
