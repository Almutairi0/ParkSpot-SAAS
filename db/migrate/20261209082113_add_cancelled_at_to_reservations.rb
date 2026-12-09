class AddCancelledAtToReservations < ActiveRecord::Migration[8.1]
  def change
    add_column :reservations, :cancelled_at, :datetime
  end
end
