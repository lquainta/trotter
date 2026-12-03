class AddAdminToUsers < ActiveRecord::Migration[8.1]
  def change
    # Admins can delete any rider or ride. Only `bin/rails trotter:make_admin[username]` turns this on.
    add_column :users, :admin, :boolean, default: false, null: false
  end
end
