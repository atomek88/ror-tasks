// Request browser notification permission on first visit
document.addEventListener('turbo:load', () => {
  // Only request if notifications are supported and not already decided
  if ("Notification" in window && Notification.permission === "default") {
    showPermissionBanner()
  }
})

function showPermissionBanner() {
  const banner = document.createElement('div')
  banner.className = 'notification-permission-banner'
  banner.innerHTML = `
    <span>📬 Enable notifications to get instant reminders for your tasks</span>
    <button id="enable-notifications">Enable Notifications</button>
    <button id="dismiss-permission">Maybe Later</button>
  `
  
  document.body.insertBefore(banner, document.body.firstChild)
  
  document.getElementById('enable-notifications')?.addEventListener('click', async () => {
    const permission = await Notification.requestPermission()
    if (permission === "granted") {
      console.log("[Notifications] Permission granted")
    }
    banner.remove()
  })
  
  document.getElementById('dismiss-permission')?.addEventListener('click', () => {
    banner.remove()
  })
}
