# == Schema Information
#
# Table name: categories
#
#  id                     :bigint           not null, primary key
#  google_type            :string
#  name                   :string           not null
#  venue_categories_count :integer          default(0), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_categories_on_google_type  (google_type) UNIQUE
#  index_categories_on_name         (name) UNIQUE
#
class Category < ApplicationRecord
  has_many(:venue_categories, :class_name => "VenueCategory", :foreign_key => "category_id", :dependent => :destroy)

  has_many(:venues, :through => :venue_categories, :source => :venue, :class_name => "Venue")

  validates(:name, { :presence => true, :uniqueness => true })
  validates(:google_type, { :uniqueness => true, :allow_blank => true })

  def to_s
    name
  end
end
