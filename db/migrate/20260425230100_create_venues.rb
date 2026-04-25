class CreateVenues < ActiveRecord::Migration[8.0]
  def change
    create_table(:venues) do |t|
      t.string(:google_place_id, null: false)
      t.string(:name, null: false)
      t.string(:formatted_address)
      t.decimal(:latitude, precision: 10, scale: 6)
      t.decimal(:longitude, precision: 10, scale: 6)
      t.string(:google_primary_type)
      t.jsonb(:google_types, default: [], null: false)
      t.jsonb(:google_address_components, default: [], null: false)
      t.jsonb(:google_attributions, default: [], null: false)
      t.string(:neighborhood_name)
      t.text(:description)
      t.datetime(:place_id_refreshed_at)
      t.integer(:reviews_count, default: 0, null: false)
      t.integer(:venue_categories_count, default: 0, null: false)

      t.timestamps
    end

    add_index(:venues, :google_place_id, unique: true)
    add_index(:venues, :google_primary_type)
    add_index(:venues, :neighborhood_name)
  end
end
