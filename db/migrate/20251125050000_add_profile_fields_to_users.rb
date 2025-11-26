class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :email, :string
    add_column :users, :password, :string
    add_column :users, :first_name, :string
    add_column :users, :last_name, :string

    add_index :users, :email
  end
end
