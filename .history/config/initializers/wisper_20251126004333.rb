# Wisper event bus configuration
# Registers subscribers to listen for published events

Rails.application.config.to_prepare do
  # Subscribe to reminder events
  Wisper.subscribe(ReminderSubscriber.new)
  Wisper.subscribe(ReminderPersistenceSubscriber.new)
  Wisper.subscribe(RealtimeReminderSubscriber.new) # Real-time ActionCable broadcasts
end
