import { Controller } from "@hotwired/stimulus"

// Theme controller for dark/light mode toggle
export default class extends Controller {
  connect() {
    // Initialize theme from localStorage or default to dark
    const savedTheme = localStorage.getItem('theme')
    const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches
    const theme = savedTheme || (prefersDark ? 'dark' : 'light')
    
    this.setTheme(theme)
    
    // Listen for system theme changes
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
      if (!localStorage.getItem('theme')) {
        this.setTheme(e.matches ? 'dark' : 'light')
      }
    })
  }

  toggle() {
    const currentTheme = document.documentElement.classList.contains('dark') ? 'dark' : 'light'
    const newTheme = currentTheme === 'dark' ? 'light' : 'dark'
    this.setTheme(newTheme)
    localStorage.setItem('theme', newTheme)
  }

  setTheme(theme) {
    if (theme === 'dark') {
      document.documentElement.classList.add('dark')
      document.body.classList.remove('bg-white', 'text-gray-900')
      document.body.classList.add('bg-gray-950', 'text-white')
    } else {
      document.documentElement.classList.remove('dark')
      document.body.classList.remove('bg-gray-950', 'text-white')
      document.body.classList.add('bg-white', 'text-gray-900')
    }
  }
}