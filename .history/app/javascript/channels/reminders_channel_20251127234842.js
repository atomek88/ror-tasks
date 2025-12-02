import consumer from "channels/consumer"

// Subscribe to the RemindersChannel for real-time reminder notifications
consumer.subscriptions.create("RemindersChannel", {
  connected() {
    console.log("[RemindersChannel] Connected to reminders stream")
  },

  disconnected() {
    console.log("[RemindersChannel] Disconnected from reminders stream")
  },

  received(data) {
    console.log("[RemindersChannel] Received:", data)
    
    if (data.type === "reminder_due") {
      this.handleReminderDue(data)
    }
  },

  handleReminderDue(data) {
    const task = data.task
    
    // Show browser notification if permitted
    this.showBrowserNotification(task)
    
    // Show in-app notification banner
    this.showInAppBanner(task)
    
    // Update reminder count badge
    this.incrementReminderCount()
    
    // Play audio alert
    this.playAudioAlert()
    
    // Dispatch custom event for dashboard to listen to
    window.dispatchEvent(new CustomEvent('reminder:due', { detail: data }))
  },

  incrementReminderCount() {
    const badge = document.getElementById('reminder-count')
    if (badge) {
      const currentCount = parseInt(badge.dataset.count || '0')
      const newCount = currentCount + 1
      badge.dataset.count = newCount
      badge.textContent = newCount
      
      // Add pulse animation
      badge.classList.add('pulse')
      setTimeout(() => badge.classList.remove('pulse'), 500)
    }
  },

  decrementReminderCount() {
    const badge = document.getElementById('reminder-count')
    if (badge) {
      const currentCount = parseInt(badge.dataset.count || '0')
      const newCount = Math.max(0, currentCount - 1)
      badge.dataset.count = newCount
      badge.textContent = newCount
    }
  },

  playAudioAlert() {
    // Try to play notification sound
    try {
      const audio = new Audio('/sounds/notification.mp3')
      audio.volume = 0.5
      audio.play().catch(error => {
        console.log('[RemindersChannel] Could not play audio:', error.message)
      })
    } catch (error) {
      console.log('[RemindersChannel] Audio not supported')
    }
  },

  showBrowserNotification(task) {
    // Check if browser notifications are supported
    if (!("Notification" in window)) {
      console.log("[RemindersChannel] Browser notifications not supported")
      return
    }

    // Check permission status
    if (Notification.permission === "granted") {
      this.createNotification(task)
    } else if (Notification.permission !== "denied") {
      // Request permission
      Notification.requestPermission().then(permission => {
        if (permission === "granted") {
          this.createNotification(task)
        }
      })
    }
  },

  createNotification(task) {
    const title = `Reminder: ${task.title}`
    const options = {
      body: task.description || "Your task reminder is due",
      icon: "/icon.png", // Update with your app icon path
      badge: "/badge.png",
      tag: `reminder-${task.id}`,
      requireInteraction: true,
      data: { taskId: task.id }
    }

    const notification = new Notification(title, options)
    
    // Click handler to focus window and navigate to task
    notification.onclick = (event) => {
      event.preventDefault()
      window.focus()
      window.location.href = `/tasks/${task.id}`
      notification.close()
    }
    
    // Auto-close after 10 seconds if not interacted with
    setTimeout(() => notification.close(), 10000)
  },

  showInAppBanner(task) {
    // Create banner element
    const banner = document.createElement('div')
    banner.className = 'reminder-banner'
    banner.dataset.taskId = task.id
    banner.innerHTML = `
      <div class="reminder-content">
        <strong>🔔 Reminder</strong>
        <p>${task.title}</p>
        ${task.description ? `<small>${task.description}</small>` : ''}
      </div>
      <button class="dismiss-btn" data-action="click->reminders#dismiss">
        Dismiss
      </button>
    `
    
    // Insert at top of page
    const container = document.querySelector('.reminder-banners') || this.createBannerContainer()
    container.insertBefore(banner, container.firstChild)
    
    // Auto-remove after 15 seconds
    setTimeout(() => banner.remove(), 15000)
  },

  createBannerContainer() {
    const container = document.createElement('div')
    container.className = 'reminder-banners'
    document.body.insertBefore(container, document.body.firstChild)
    return container
  }
})
