import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["code"]

  connect() {
    this.addCopyButtons()
  }

  addCopyButtons() {
    const codeBlocks = this.element.querySelectorAll('.highlight pre')
    
    codeBlocks.forEach((block, index) => {
      // Create copy button
      const button = document.createElement('button')
      button.className = 'absolute top-2 right-2 px-3 py-1 bg-gray-700 hover:bg-gray-600 text-gray-300 text-xs rounded transition-colors duration-200 opacity-70 hover:opacity-100'
      button.textContent = 'Copy'
      button.setAttribute('data-action', 'click->code-highlight#copyCode')
      button.setAttribute('data-code-highlight-index-param', index)
      
      // Make parent relative positioned
      const parent = block.parentElement
      parent.style.position = 'relative'
      parent.appendChild(button)
    })
  }

  copyCode(event) {
    const index = parseInt(event.params.index)
    const codeBlocks = this.element.querySelectorAll('.highlight pre')
    const codeBlock = codeBlocks[index]
    
    if (codeBlock) {
      const code = codeBlock.textContent
      
      navigator.clipboard.writeText(code).then(() => {
        const button = event.target
        const originalText = button.textContent
        button.textContent = 'Copied!'
        button.classList.add('bg-green-600')
        
        setTimeout(() => {
          button.textContent = originalText
          button.classList.remove('bg-green-600')
        }, 2000)
      }).catch(() => {
        // Fallback for older browsers
        const textarea = document.createElement('textarea')
        textarea.value = code
        document.body.appendChild(textarea)
        textarea.select()
        document.execCommand('copy')
        document.body.removeChild(textarea)
        
        const button = event.target
        const originalText = button.textContent
        button.textContent = 'Copied!'
        button.classList.add('bg-green-600')
        
        setTimeout(() => {
          button.textContent = originalText
          button.classList.remove('bg-green-600')
        }, 2000)
      })
    }
  }
}