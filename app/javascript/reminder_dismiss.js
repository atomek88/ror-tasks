// Handle reminder dismissal and decrement count
import consumer from "./channels/consumer"

document.addEventListener('turbo:load', () => {
  // Listen for reminder dismissal
  document.addEventListener('click', (event) => {
    const dismissButton = event.target.closest('button[data-reminder-dismiss]')
    if (dismissButton) {
      // Get the channel subscription and decrement count
      const subscription = consumer.subscriptions.subscriptions.find(
        sub => sub.identifier.includes('RemindersChannel')
      )
      
      if (subscription) {
        subscription.decrementReminderCount()
      }
    }
  })
  
  // Listen for custom reminder dismissed events
  window.addEventListener('reminder:dismissed', () => {
    const subscription = consumer.subscriptions.subscriptions.find(
      sub => sub.identifier.includes('RemindersChannel')
    )
    
    if (subscription) {
      subscription.decrementReminderCount()
    }
  })
})
