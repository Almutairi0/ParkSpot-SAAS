class CreateLots < ActiveRecord::Migration[8.1]
  def change
    create_table :lots do |t|
      t.string :name, null: false
      t.integer :capacity, null: false

      t.timestamps
    end
    add_index :lots, :name, unique: true
  end
end
