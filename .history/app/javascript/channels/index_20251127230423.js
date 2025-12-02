// Load all the channels within this directory and all subdirectories.
// Channel files must be named *_channel.js.

// const channels = import.meta.glob('./**/*_channel.js', { eager: true })
// Import channels explicitly for importmap compatibility
import "./reminders_channel"
