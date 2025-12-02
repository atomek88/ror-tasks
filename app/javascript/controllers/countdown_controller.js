import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="countdown"
export default class extends Controller {
  static values = {
    scheduledFor: String
  }

  static targets = ["display"]

  connect() {
    console.log("[Countdown Controller] Connected to element:", this.element)
    console.log("[Countdown Controller] scheduledForValue:", this.scheduledForValue)
    
    if (!this.scheduledForValue) {
      // No scheduled_for timestamp, hide countdown gracefully
      console.warn("[Countdown Controller] No scheduledForValue, hiding element")
      this.element.style.display = "none"
      return
    }

    // Parse the scheduled time
    this.scheduledTime = new Date(this.scheduledForValue)
    
    // Check if valid date
    if (isNaN(this.scheduledTime.getTime())) {
      console.warn("[Countdown Controller] Invalid scheduled_for timestamp:", this.scheduledForValue)
      this.element.style.display = "none"
      return
    }

    console.log("[Countdown Controller] Parsed time:", this.scheduledTime)

    // Initial update
    this.updateCountdown()

    // Update every 60 seconds (1 minute)
    this.intervalId = setInterval(() => {
      this.updateCountdown()
    }, 60000)
  }

  disconnect() {
    // Clean up interval to prevent memory leaks
    if (this.intervalId) {
      clearInterval(this.intervalId)
    }
  }

  updateCountdown() {
    const now = new Date()
    const timeDiff = this.scheduledTime - now // milliseconds

    // Convert to minutes
    const minutesDiff = Math.floor(timeDiff / 1000 / 60)

    let displayText = ""
    let statusClass = ""

    if (minutesDiff < 0) {
      // Overdue
      displayText = "⏰ Reminder overdue"
      statusClass = "countdown-overdue"
    } else if (minutesDiff < 1) {
      // Due now (less than 1 minute)
      displayText = "⏰ Reminder due now!"
      statusClass = "countdown-due-now"
    } else if (minutesDiff < 60) {
      // Less than 1 hour - show minutes only
      displayText = `⏰ Reminder in: ${minutesDiff}m`
      statusClass = "countdown-urgent"
    } else {
      // 1 hour or more - show hours and minutes
      const hours = Math.floor(minutesDiff / 60)
      const minutes = minutesDiff % 60
      displayText = `⏰ Reminder in: ${hours}h ${minutes}m`
      statusClass = "countdown-normal"
    }

    console.log("[Countdown Controller] Update:", {
      displayText,
      statusClass,
      minutesDiff,
      hasDisplayTarget: this.hasDisplayTarget
    })

    // Update the display
    if (this.hasDisplayTarget) {
      this.displayTarget.textContent = displayText
    } else {
      this.element.textContent = displayText
    }

    // Update CSS class for styling
    // Preserve base classes (countdown, countdown-inline, countdown-compact, countdown-large)
    const baseClasses = this.element.className.match(/countdown(-\w+)?/g) || []
    const preservedClasses = baseClasses.filter(c => ['countdown', 'countdown-inline', 'countdown-compact', 'countdown-large'].includes(c))
    
    // Remove old state classes and add new one
    this.element.className = this.element.className.replace(/countdown-(overdue|due-now|urgent|normal)/g, '')
    this.element.classList.add(statusClass)
    
    console.log("[Countdown Controller] Element classes:", this.element.className)
  }
}
