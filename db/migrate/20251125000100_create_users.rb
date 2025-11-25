class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :display_name
      t.string :timezone
      t.jsonb :settings, default: {}, null: false

      t.timestamps
    end
  end
end
