class Columns::AutoClosesController < ApplicationController
  include ColumnScoped

  def create
    @column.update!(auto_close_disabled: true)
  end

  def destroy
    @column.transaction do
      @column.update!(auto_close_disabled: false)
      @column.cards.update_all(last_active_at: Time.current)
    end
  end
end
