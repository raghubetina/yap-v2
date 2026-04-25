class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table(:categories) do |t|
      t.string(:name, null: false)
      t.string(:google_type)
      t.integer(:venue_categories_count, default: 0, null: false)

      t.timestamps
    end

    add_index(:categories, :name, unique: true)
    add_index(:categories, :google_type, unique: true)
  end
end
