import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="autosave"
export default class extends Controller {
  static targets = ["field", "status"]
  static values = { url: String, interval: { type: Number, default: 30000 } } // 30 seconds

  connect() {
    console.log("Autosave controller connected")
    this.hasChanges = false
    this.isSaving = false
    this.lastSaveTime = null
    
    // Start the autosave timer
    this.startAutosave()
    
    // Update status display
    this.updateStatus()
    
    // Track changes on form fields
    this.setupChangeTracking()
  }

  disconnect() {
    this.stopAutosave()
  }

  setupChangeTracking() {
    this.fieldTargets.forEach(field => {
      field.addEventListener('input', () => this.markAsChanged())
      field.addEventListener('change', () => this.markAsChanged())
    })
  }

  markAsChanged() {
    if (!this.isSaving) {
      this.hasChanges = true
      this.updateStatus("Unsaved changes")
    }
  }

  scheduleAutosave() {
    // Called from form inputs to trigger immediate autosave check
    if (this.hasChanges && !this.isSaving) {
      // Clear existing timer and set a short delay
      this.stopAutosave()
      setTimeout(() => {
        if (this.hasChanges) {
          this.performAutosave()
        }
        this.startAutosave() // Restart regular interval
      }, 1000) // 1 second delay after user stops typing
    }
  }

  startAutosave() {
    this.autosaveTimer = setInterval(() => {
      if (this.hasChanges && !this.isSaving) {
        this.performAutosave()
      }
    }, this.intervalValue)
  }

  stopAutosave() {
    if (this.autosaveTimer) {
      clearInterval(this.autosaveTimer)
      this.autosaveTimer = null
    }
  }

  async performAutosave() {
    if (this.isSaving || !this.hasChanges) {
      return
    }

    this.isSaving = true
    this.updateStatus("Saving...")

    try {
      const form = this.element.querySelector('form')
      const formData = new FormData(form)
      
      // Force draft status for autosave
      formData.set('blog_post[status]', 'draft')

      const response = await fetch(this.urlValue, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content,
          'Accept': 'application/json'
        },
        body: formData
      })

      if (response.ok) {
        const data = await response.json()
        this.hasChanges = false
        this.lastSaveTime = new Date()
        this.updateStatus(`Saved at ${this.formatTime(this.lastSaveTime)}`)
        
        // Update the form action URL if this is a new post
        if (data.id && form.action.includes('/new')) {
          form.action = form.action.replace('/new', `/${data.id}`)
          // Update the preview URL as well
          const previewController = this.application.getControllerForElementAndIdentifier(
            document.querySelector('[data-controller~="preview"]'), 
            "preview"
          )
          if (previewController) {
            previewController.urlValue = previewController.urlValue.replace('/new/preview', `/${data.id}/preview`)
          }
        }
      } else {
        throw new Error('Autosave failed')
      }
    } catch (error) {
      console.error('Autosave error:', error)
      this.updateStatus("Save failed - will retry")
    } finally {
      this.isSaving = false
    }
  }

  // Manual save trigger
  save() {
    if (this.hasChanges) {
      this.performAutosave()
    }
  }

  updateStatus(message = null) {
    if (this.hasStatusTarget) {
      if (message) {
        this.statusTarget.textContent = message
      } else if (this.lastSaveTime) {
        this.statusTarget.textContent = `Last saved: ${this.formatTime(this.lastSaveTime)}`
      } else {
        this.statusTarget.textContent = "Last saved: Never"
      }
    }
  }

  formatTime(date) {
    return date.toLocaleTimeString([], { 
      hour: '2-digit', 
      minute: '2-digit',
      second: '2-digit'
    })
  }

  // Handle page unload to warn about unsaved changes
  beforeUnload(event) {
    if (this.hasChanges && !this.isSaving) {
      event.preventDefault()
      event.returnValue = 'You have unsaved changes. Are you sure you want to leave?'
      return event.returnValue
    }
  }

  // Add event listener for page unload
  initialize() {
    window.addEventListener('beforeunload', (event) => this.beforeUnload(event))
  }
}