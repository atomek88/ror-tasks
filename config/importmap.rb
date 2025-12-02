# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin "@rails/actioncable", to: "@rails--actioncable.js" # @8.1.100
pin_all_from "app/javascript/controllers", under: "controllers"

# Pin ActionCable channels
pin_all_from "app/javascript/channels", under: "channels"

# Pin custom JavaScript modules
pin "notification_permission", to: "notification_permission.js"
pin "reminder_dismiss", to: "reminder_dismiss.js"
