Rails.application.config.after_initialize do
  Wisper.subscribe(ReminderSubscriber.new)
  Wisper.subscribe(ReminderPersistenceSubscriber.new)
  Wisper.subscribe(RealtimeReminderSubscriber.new) # Real-time ActionCable broadcasts
end
