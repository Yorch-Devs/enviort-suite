import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="recipients"
export default class extends Controller {
  onClickHome() {
    document.getElementById('home-fields').classList.remove('hidden');
    document.getElementById('office-fields').classList.add('hidden');
  }

  onClickPickUp() {
    document.getElementById('home-fields').classList.add('hidden');
    document.getElementById('office-fields').classList.remove('hidden');
  }
}
