import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="recaptcha"
export default class extends Controller {
  static values = {
    sitekey: String,
    action: String
  }

  connect() {
    console.log("ASDASDASD")
    // Ensure grecaptcha is loaded
    if (typeof grecaptcha === 'undefined') {
      console.warn('reCAPTCHA not loaded')
      return
    }

    // Store the form for later submission
    this.form = this.element.closest('form')
  }

  // This method is called when the button is clicked
  execute(event) {
    console.log("Execute method called")
    event.preventDefault()

    // Check if grecaptcha is available (production) or if we're in development
    if (typeof grecaptcha !== 'undefined') {
      console.log('grecaptcha available, executing reCAPTCHA v3')
      const action = event.target.dataset.recaptchaAction || 'submit'
      grecaptcha.ready(() => {
        grecaptcha.execute(this.sitekeyValue, {action: action}).then((token) => {
          this.onSubmit(token)
        })
      })
    } else {
      // Development mode - submit form directly
      console.log('Development mode: submitting form without reCAPTCHA')
      this.submitForm()
    }
  }

  // This method is called by reCAPTCHA after successful verification
  onSubmit(token) {
    // Add the token to the form
    let tokenInput = this.form.querySelector('input[name="g-recaptcha-response"]')
    if (!tokenInput) {
      tokenInput = document.createElement('input')
      tokenInput.type = 'hidden'
      tokenInput.name = 'g-recaptcha-response'
      this.form.appendChild(tokenInput)
    }
    tokenInput.value = token

    // Submit the form
    this.submitForm()
  }

  submitForm() {
    // Check if this is a Turbo form
    if (this.form.dataset.turbo === 'false') {
      this.form.submit()
    } else {
      // Use Turbo submit for AJAX forms
      this.form.requestSubmit()
    }
  }

  reset() {
    // Reset reCAPTCHA after form submission or error
    if (typeof grecaptcha !== 'undefined') {
      grecaptcha.reset()
    }
  }
}
