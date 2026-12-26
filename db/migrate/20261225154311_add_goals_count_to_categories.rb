class AddGoalsCountToCategories < ActiveRecord::Migration[7.1]
  def up
    add_column :categories, :goals_count, :integer, default: 0, null: false

    execute <<~SQL
      UPDATE categories
      SET goals_count = (
        SELECT COUNT(*)
        FROM goals
        WHERE goals.category_id = categories.id
      )
    SQL
  end

  def down
    remove_column :categories, :goals_count
  end
end
