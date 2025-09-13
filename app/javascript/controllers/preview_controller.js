import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="preview"
export default class extends Controller {
  static targets = ["content"]
  static values = { url: String }

  connect() {
    console.log("Preview controller connected")
    this.updateTimeout = null
    this.lastContent = ""
    this.updateDelay = 50 // 50ms delay for <100ms target
  }

  disconnect() {
    if (this.updateTimeout) {
      clearTimeout(this.updateTimeout)
    }
  }

  update(event) {
    // Debounce updates to avoid excessive requests
    if (this.updateTimeout) {
      clearTimeout(this.updateTimeout)
    }

    // Get all form data for preview
    const form = event.target.closest('form')
    const formData = new FormData(form)
    
    // Check if content actually changed
    const currentContent = this.buildContentString(formData)
    if (currentContent === this.lastContent) {
      return
    }
    
    this.lastContent = currentContent

    this.updateTimeout = setTimeout(() => {
      this.performUpdate(formData)
    }, this.updateDelay)
  }

  buildContentString(formData) {
    // Build a string representation of the content that matters for preview
    const title = formData.get('blog_post[title]') || ''
    const content = formData.get('blog_post[content]') || ''
    const category = formData.get('blog_post[category]') || ''
    const excerpt = formData.get('blog_post[excerpt]') || ''
    const featuredImage = formData.get('blog_post[featured_image]') || ''
    
    return `${title}|${content}|${category}|${excerpt}|${featuredImage}`
  }

  async performUpdate(formData) {
    try {
      // Show loading indicator
      this.showLoadingState()

      const response = await fetch(this.urlValue, {
        method: 'PATCH',
        headers: {
          'Accept': 'text/vnd.turbo-stream.html',
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        },
        body: formData
      })

      if (response.ok) {
        const html = await response.text()
        // Turbo will automatically handle the turbo-stream response
        Turbo.renderStreamMessage(html)
      }
    } catch (error) {
      console.error('Preview update failed:', error)
    } finally {
      this.hideLoadingState()
    }
  }

  showLoadingState() {
    const previewFrame = document.getElementById('blog-post-preview')
    if (previewFrame) {
      previewFrame.style.opacity = '0.7'
      previewFrame.style.pointerEvents = 'none'
    }
  }

  hideLoadingState() {
    const previewFrame = document.getElementById('blog-post-preview')
    if (previewFrame) {
      previewFrame.style.opacity = '1'
      previewFrame.style.pointerEvents = 'auto'
    }
  }

  // Handle manual refresh
  refresh() {
    const form = document.querySelector('[data-controller~="preview"] form')
    if (form) {
      const formData = new FormData(form)
      this.performUpdate(formData)
    }
  }
}