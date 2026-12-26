class CreateGoals < ActiveRecord::Migration[7.1]
  def change
    create_table :goals do |t|
      t.references :category, null: false, foreign_key: true
      t.references :unit, null: false, foreign_key: true
      t.string :name, null: false
      t.decimal :target_value, precision: 10, scale: 2, null: false
      t.date :deadline, null: false
      t.text :memo

      t.timestamps
    end
  end
end
