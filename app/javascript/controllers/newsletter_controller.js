import { Controller } from "@hotwired/stimulus"

// Newsletter subscription controller
export default class extends Controller {
  static targets = ["form", "input", "button", "message"]
  
  connect() {
    this.originalButtonText = this.buttonTarget.textContent
  }

  async submit(event) {
    event.preventDefault()
    
    const email = this.inputTarget.value.trim()
    if (!email || !this.isValidEmail(email)) {
      this.showMessage('Please enter a valid email address.', 'error')
      return
    }

    this.setLoading(true)

    try {
      const formData = new FormData(this.formTarget)
      const response = await fetch(this.formTarget.action, {
        method: 'POST',
        body: formData,
        headers: {
          'X-Requested-With': 'XMLHttpRequest',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      })

      if (response.ok) {
        this.showMessage('Thanks for subscribing! Check your email for confirmation.', 'success')
        this.inputTarget.value = ''
      } else {
        const errorData = await response.json()
        this.showMessage(errorData.message || 'Something went wrong. Please try again.', 'error')
      }
    } catch (error) {
      console.error('Newsletter subscription error:', error)
      this.showMessage('Network error. Please check your connection and try again.', 'error')
    } finally {
      this.setLoading(false)
    }
  }

  setLoading(loading) {
    this.buttonTarget.disabled = loading
    
    if (loading) {
      this.buttonTarget.innerHTML = `
        <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        Subscribing...
      `
      this.buttonTarget.classList.add('loading')
    } else {
      this.buttonTarget.textContent = this.originalButtonText
      this.buttonTarget.classList.remove('loading')
    }
  }

  showMessage(text, type) {
    // Create or update message element
    let messageEl = this.element.querySelector('.newsletter-message')
    if (!messageEl) {
      messageEl = document.createElement('div')
      messageEl.className = 'newsletter-message mt-2 text-sm'
      this.formTarget.appendChild(messageEl)
    }

    messageEl.textContent = text
    messageEl.className = `newsletter-message mt-2 text-sm ${
      type === 'success' ? 'text-green-400' : 'text-red-400'
    }`

    // Auto-hide after 5 seconds
    setTimeout(() => {
      if (messageEl) {
        messageEl.remove()
      }
    }, 5000)
  }

  isValidEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    return emailRegex.test(email)
  }
}