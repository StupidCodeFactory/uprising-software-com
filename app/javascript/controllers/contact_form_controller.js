import { Controller } from "@hotwired/stimulus"

// Contact form controller with validation and loading states
export default class extends Controller {
  static targets = ["form", "submit", "name", "email", "company", "phone", "message", "projectType", "budget"]
  
  connect() {
    this.originalSubmitText = this.submitTarget.textContent
    this.setupValidation()
  }

  setupValidation() {
    // Real-time validation for email
    if (this.hasEmailTarget) {
      this.emailTarget.addEventListener('blur', () => this.validateEmail())
      this.emailTarget.addEventListener('input', () => this.clearEmailError())
    }

    // Real-time validation for required fields
    this.requiredFields().forEach(field => {
      field.addEventListener('blur', () => this.validateRequired(field))
      field.addEventListener('input', () => this.clearFieldError(field))
    })
  }

  async submit(event) {
    event.preventDefault()
    
    if (!this.validateForm()) {
      return
    }

    this.setLoading(true)

    try {
      const formData = new FormData(this.formTarget)
      
      // Add UTM parameters if available
      const urlParams = new URLSearchParams(window.location.search)
      const utmParams = {}
      for (const [key, value] of urlParams.entries()) {
        if (key.startsWith('utm_')) {
          utmParams[key] = value
        }
      }
      if (Object.keys(utmParams).length > 0) {
        formData.append('inquiry[utm_params]', JSON.stringify(utmParams))
      }

      const response = await fetch(this.formTarget.action, {
        method: 'POST',
        body: formData,
        headers: {
          'X-Requested-With': 'XMLHttpRequest',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      })

      if (response.ok) {
        this.showSuccessMessage()
        this.resetForm()
        
        // Track conversion event (if analytics is available)
        if (typeof gtag !== 'undefined') {
          gtag('event', 'conversion', {
            'send_to': 'AW-CONVERSION_ID/CONVERSION_LABEL', // Replace with actual conversion tracking
            'transaction_id': Date.now().toString()
          })
        }
      } else {
        const errorData = await response.json()
        this.showErrorMessage(errorData.message || 'Please check your information and try again.')
      }
    } catch (error) {
      console.error('Contact form submission error:', error)
      this.showErrorMessage('Network error. Please check your connection and try again.')
    } finally {
      this.setLoading(false)
    }
  }

  validateForm() {
    let isValid = true

    // Validate required fields
    this.requiredFields().forEach(field => {
      if (!this.validateRequired(field)) {
        isValid = false
      }
    })

    // Validate email format
    if (this.hasEmailTarget && !this.validateEmail()) {
      isValid = false
    }

    // Validate phone format (if provided)
    if (this.hasPhoneTarget && this.phoneTarget.value && !this.validatePhone()) {
      isValid = false
    }

    return isValid
  }

  validateRequired(field) {
    const value = field.value.trim()
    const isValid = value.length > 0

    if (!isValid) {
      this.showFieldError(field, 'This field is required.')
    } else {
      this.clearFieldError(field)
    }

    return isValid
  }

  validateEmail() {
    const email = this.emailTarget.value.trim()
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    const isValid = emailRegex.test(email)

    if (!isValid && email.length > 0) {
      this.showFieldError(this.emailTarget, 'Please enter a valid email address.')
    } else {
      this.clearFieldError(this.emailTarget)
    }

    return isValid
  }

  validatePhone() {
    const phone = this.phoneTarget.value.trim()
    const phoneRegex = /^[\+]?[1-9][\d]{0,15}$/
    const isValid = phoneRegex.test(phone.replace(/[\s\-\(\)]/g, ''))

    if (!isValid) {
      this.showFieldError(this.phoneTarget, 'Please enter a valid phone number.')
    } else {
      this.clearFieldError(this.phoneTarget)
    }

    return isValid
  }

  showFieldError(field, message) {
    this.clearFieldError(field)
    
    const errorEl = document.createElement('div')
    errorEl.className = 'form-error'
    errorEl.textContent = message
    errorEl.id = `${field.id}-error`
    
    field.classList.add('border-red-500', 'focus:ring-red-500')
    field.parentNode.appendChild(errorEl)
    
    // Add ARIA attributes for accessibility
    field.setAttribute('aria-invalid', 'true')
    field.setAttribute('aria-describedby', errorEl.id)
  }

  clearFieldError(field) {
    const errorEl = field.parentNode.querySelector('.form-error')
    if (errorEl) {
      errorEl.remove()
    }
    
    field.classList.remove('border-red-500', 'focus:ring-red-500')
    field.removeAttribute('aria-invalid')
    field.removeAttribute('aria-describedby')
  }

  clearEmailError() {
    if (this.hasEmailTarget) {
      this.clearFieldError(this.emailTarget)
    }
  }

  setLoading(loading) {
    this.submitTarget.disabled = loading
    
    if (loading) {
      this.submitTarget.innerHTML = `
        <svg class="animate-spin -ml-1 mr-2 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        Sending...
      `
      this.submitTarget.classList.add('loading')
    } else {
      this.submitTarget.textContent = this.originalSubmitText
      this.submitTarget.classList.remove('loading')
    }
  }

  showSuccessMessage() {
    const successHTML = `
      <div class="bg-green-900/50 border border-green-600 rounded-lg p-6 text-center">
        <div class="flex items-center justify-center w-12 h-12 mx-auto mb-4 bg-green-600 rounded-full">
          <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
          </svg>
        </div>
        <h3 class="text-xl font-semibold text-white mb-2">Message Sent Successfully!</h3>
        <p class="text-gray-300">Thanks for reaching out. We'll get back to you within 24 hours.</p>
      </div>
    `
    
    this.formTarget.innerHTML = successHTML
  }

  showErrorMessage(message) {
    // Create or update error message element
    let messageEl = this.element.querySelector('.form-message')
    if (!messageEl) {
      messageEl = document.createElement('div')
      messageEl.className = 'form-message bg-red-900/50 border border-red-600 rounded-lg p-4 mb-6'
      this.formTarget.insertBefore(messageEl, this.formTarget.firstChild)
    }

    messageEl.innerHTML = `
      <div class="flex">
        <div class="flex-shrink-0">
          <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
            <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
          </svg>
        </div>
        <div class="ml-3">
          <p class="text-sm text-red-300">${message}</p>
        </div>
      </div>
    `

    // Auto-hide after 10 seconds
    setTimeout(() => {
      if (messageEl) {
        messageEl.remove()
      }
    }, 10000)
  }

  resetForm() {
    this.formTarget.reset()
    
    // Clear any remaining error states
    this.requiredFields().forEach(field => this.clearFieldError(field))
    if (this.hasEmailTarget) this.clearFieldError(this.emailTarget)
    if (this.hasPhoneTarget) this.clearFieldError(this.phoneTarget)
  }

  requiredFields() {
    const required = []
    if (this.hasNameTarget) required.push(this.nameTarget)
    if (this.hasEmailTarget) required.push(this.emailTarget)
    if (this.hasMessageTarget) required.push(this.messageTarget)
    return required
  }
}