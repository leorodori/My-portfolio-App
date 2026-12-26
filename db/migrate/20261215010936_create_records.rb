class CreateRecords < ActiveRecord::Migration[7.1]
  def change
    create_table :records do |t|
      t.references :goal, null: false, foreign_key: true
      t.date :recorded_on, null: false
      t.decimal :value, null: false
      t.text :memo

      t.timestamps
    end
  end
end
