import { Controller } from "@hotwired/stimulus"

// Mobile menu controller for responsive navigation
export default class extends Controller {
  static targets = ["menu", "hamburger", "close"]
  
  connect() {
    this.isOpen = false
  }

  toggle() {
    this.isOpen = !this.isOpen
    
    if (this.isOpen) {
      this.open()
    } else {
      this.close()
    }
  }

  open() {
    this.menuTarget.classList.remove('hidden')
    this.menuTarget.classList.add('block')
    
    // Toggle hamburger/close icons
    const hamburgerLines = this.element.querySelectorAll('.hamburger-line')
    const closeLines = this.element.querySelectorAll('.close-line')
    
    hamburgerLines.forEach(line => line.classList.add('hidden'))
    closeLines.forEach(line => line.classList.remove('hidden'))
    
    // Prevent body scroll when menu is open
    document.body.style.overflow = 'hidden'
    
    this.isOpen = true
  }

  close() {
    this.menuTarget.classList.add('hidden')
    this.menuTarget.classList.remove('block')
    
    // Toggle hamburger/close icons
    const hamburgerLines = this.element.querySelectorAll('.hamburger-line')
    const closeLines = this.element.querySelectorAll('.close-line')
    
    hamburgerLines.forEach(line => line.classList.remove('hidden'))
    closeLines.forEach(line => line.classList.add('hidden'))
    
    // Restore body scroll
    document.body.style.overflow = ''
    
    this.isOpen = false
  }

  // Close menu when clicking outside
  handleOutsideClick(event) {
    if (this.isOpen && !this.element.contains(event.target)) {
      this.close()
    }
  }

  // Close menu on escape key
  handleEscapeKey(event) {
    if (event.key === 'Escape' && this.isOpen) {
      this.close()
    }
  }

  // Close menu when clicking on a link (for mobile)
  closeOnLinkClick() {
    if (this.isOpen) {
      setTimeout(() => this.close(), 100)
    }
  }
}