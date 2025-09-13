import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="clipboard"
export default class extends Controller {
  static values = { text: String }

  copy() {
    navigator.clipboard.writeText(this.textValue).then(() => {
      // Show success feedback
      this.showCopySuccess()
    }).catch(err => {
      console.error('Failed to copy: ', err)
      // Fallback for older browsers
      this.fallbackCopy()
    })
  }

  showCopySuccess() {
    const originalText = this.element.textContent
    this.element.textContent = 'Copied!'
    this.element.classList.add('bg-green-100', 'text-green-800')
    
    setTimeout(() => {
      this.element.textContent = originalText
      this.element.classList.remove('bg-green-100', 'text-green-800')
    }, 2000)
  }

  fallbackCopy() {
    // Fallback method for older browsers
    const textArea = document.createElement('textarea')
    textArea.value = this.textValue
    document.body.appendChild(textArea)
    textArea.focus()
    textArea.select()
    
    try {
      document.execCommand('copy')
      this.showCopySuccess()
    } catch (err) {
      console.error('Fallback copy failed: ', err)
    }
    
    document.body.removeChild(textArea)
  }
}