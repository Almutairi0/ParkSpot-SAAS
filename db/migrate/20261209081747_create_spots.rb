class CreateSpots < ActiveRecord::Migration[8.1]
  def change
    create_table :spots do |t|
      t.references :lot, null: false, foreign_key: true
      t.string :label, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :spots, [ :lot_id, :label ], unique: true
  end
end
