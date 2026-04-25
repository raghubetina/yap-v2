class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table(:reviews) do |t|
      t.references(:venue, null: false, foreign_key: true)
      t.references(:reviewer, null: false, foreign_key: { to_table: :users })
      t.integer(:rating, null: false)
      t.text(:body, null: false)

      t.timestamps
    end

    add_index(:reviews, [:venue_id, :reviewer_id], unique: true)
  end
end
