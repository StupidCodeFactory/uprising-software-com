import { Controller } from "@hotwired/stimulus"

// Scroll to top button controller
export default class extends Controller {
  connect() {
    this.handleScroll = this.handleScroll.bind(this)
    window.addEventListener('scroll', this.handleScroll)
    this.handleScroll() // Check initial scroll position
  }

  disconnect() {
    window.removeEventListener('scroll', this.handleScroll)
  }

  handleScroll() {
    const scrollTop = window.pageYOffset || document.documentElement.scrollTop
    const showThreshold = 300 // Show button after scrolling 300px
    
    if (scrollTop > showThreshold) {
      this.element.classList.add('back-to-top--visible')
    } else {
      this.element.classList.remove('back-to-top--visible')
    }
  }

  scrollToTop() {
    window.scrollTo({
      top: 0,
      behavior: 'smooth'
    })
  }
}