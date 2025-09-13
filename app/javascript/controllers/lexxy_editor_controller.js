import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="lexxy-editor"
export default class extends Controller {
  static targets = ["editor"]
  static values = { previewUrl: String }

  connect() {
    console.log("Lexxy editor controller connected")
    this.setupEditor()
  }

  setupEditor() {
    // Configure Lexxy editor for developer-focused content
    const editorElement = this.editorTarget
    
    if (editorElement) {
      // Add custom toolbar configuration for code-focused writing
      this.configureToolbar(editorElement)
      
      // Setup keyboard shortcuts
      this.setupKeyboardShortcuts(editorElement)
      
      // Setup drag and drop for images
      this.setupImageDragDrop(editorElement)
    }
  }

  configureToolbar(element) {
    // Custom toolbar configuration for developer content
    // This would be specific to Lexxy's API once the gem is properly installed
    console.log("Configuring toolbar for developer content")
    
    // Add code block button, language selector, etc.
    // This will be implemented based on Lexxy's actual API
  }

  setupKeyboardShortcuts(element) {
    element.addEventListener('keydown', (event) => {
      // Ctrl/Cmd + B for bold
      if ((event.ctrlKey || event.metaKey) && event.key === 'b') {
        event.preventDefault()
        this.toggleBold()
      }
      
      // Ctrl/Cmd + I for italic
      if ((event.ctrlKey || event.metaKey) && event.key === 'i') {
        event.preventDefault()
        this.toggleItalic()
      }
      
      // Ctrl/Cmd + K for code block
      if ((event.ctrlKey || event.metaKey) && event.key === 'k') {
        event.preventDefault()
        this.insertCodeBlock()
      }
      
      // Ctrl/Cmd + Shift + L for language selection
      if ((event.ctrlKey || event.metaKey) && event.shiftKey && event.key === 'L') {
        event.preventDefault()
        this.showLanguageSelector()
      }
    })
  }

  setupImageDragDrop(element) {
    element.addEventListener('dragover', (event) => {
      event.preventDefault()
      element.classList.add('drag-over')
    })

    element.addEventListener('dragleave', (event) => {
      event.preventDefault()
      element.classList.remove('drag-over')
    })

    element.addEventListener('drop', (event) => {
      event.preventDefault()
      element.classList.remove('drag-over')
      
      const files = Array.from(event.dataTransfer.files)
      const imageFiles = files.filter(file => file.type.startsWith('image/'))
      
      if (imageFiles.length > 0) {
        this.handleImageUpload(imageFiles[0])
      }
    })
  }

  toggleBold() {
    // Implement bold toggle - this would use Lexxy's API
    console.log("Toggling bold")
  }

  toggleItalic() {
    // Implement italic toggle - this would use Lexxy's API
    console.log("Toggling italic")
  }

  insertCodeBlock() {
    // Insert code block with language selection
    console.log("Inserting code block")
    this.showLanguageSelector()
  }

  showLanguageSelector() {
    // Show language selector modal/dropdown
    const languages = [
      'javascript', 'ruby', 'python', 'java', 'php', 'go', 'rust',
      'typescript', 'css', 'html', 'sql', 'bash', 'json', 'yaml'
    ]
    
    // This would show a modal or dropdown for language selection
    // For now, just insert a basic code block
    console.log("Language selector would show here", languages)
  }

  async handleImageUpload(file) {
    // Show upload progress
    this.showUploadProgress()
    
    try {
      const formData = new FormData()
      formData.append('image', file)
      
      const response = await fetch('/admin/images', {
        method: 'POST',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        },
        body: formData
      })
      
      if (response.ok) {
        const result = await response.json()
        this.insertImageAtCursor(result.url, file.name)
      } else {
        throw new Error('Upload failed')
      }
    } catch (error) {
      console.error('Image upload failed:', error)
      this.showUploadError()
    } finally {
      this.hideUploadProgress()
    }
  }

  insertImageAtCursor(url, alt) {
    // Insert image markdown at cursor position
    // This would use Lexxy's API to insert content
    const imageMarkdown = `![${alt}](${url})`
    console.log("Would insert:", imageMarkdown)
  }

  showUploadProgress() {
    // Show upload progress indicator
    console.log("Showing upload progress")
  }

  hideUploadProgress() {
    // Hide upload progress indicator
    console.log("Hiding upload progress")
  }

  showUploadError() {
    // Show upload error message
    console.log("Showing upload error")
  }
}