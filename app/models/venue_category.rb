# == Schema Information
#
# Table name: venue_categories
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  category_id :bigint           not null
#  venue_id    :bigint           not null
#
# Indexes
#
#  index_venue_categories_on_category_id               (category_id)
#  index_venue_categories_on_venue_id                  (venue_id)
#  index_venue_categories_on_venue_id_and_category_id  (venue_id,category_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (category_id => categories.id)
#  fk_rails_...  (venue_id => venues.id)
#
class VenueCategory < ApplicationRecord
  belongs_to(:venue, :class_name => "Venue", :foreign_key => "venue_id", :counter_cache => true)

  belongs_to(:category, :class_name => "Category", :foreign_key => "category_id", :counter_cache => true)

  validates(:category_id, { :uniqueness => { :scope => :venue_id } })
end
