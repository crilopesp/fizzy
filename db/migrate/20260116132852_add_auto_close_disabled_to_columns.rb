class AddAutoCloseDisabledToColumns < ActiveRecord::Migration[8.2]
  def change
    add_column :columns, :auto_close_disabled, :boolean, default: false, null: false
  end
end
