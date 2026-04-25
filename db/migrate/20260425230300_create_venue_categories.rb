class CreateVenueCategories < ActiveRecord::Migration[8.0]
  def change
    create_table(:venue_categories) do |t|
      t.references(:venue, null: false, foreign_key: true)
      t.references(:category, null: false, foreign_key: true)

      t.timestamps
    end

    add_index(:venue_categories, [:venue_id, :category_id], unique: true)
  end
end
