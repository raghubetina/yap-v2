# == Schema Information
#
# Table name: venues
#
#  id                        :bigint           not null, primary key
#  description               :text
#  formatted_address         :string
#  google_address_components :jsonb            not null
#  google_attributions       :jsonb            not null
#  google_primary_type       :string
#  google_types              :jsonb            not null
#  latitude                  :decimal(10, 6)
#  longitude                 :decimal(10, 6)
#  name                      :string           not null
#  neighborhood_name         :string
#  place_id_refreshed_at     :datetime
#  reviews_count             :integer          default(0), not null
#  venue_categories_count    :integer          default(0), not null
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  google_place_id           :string           not null
#
# Indexes
#
#  index_venues_on_google_place_id      (google_place_id) UNIQUE
#  index_venues_on_google_primary_type  (google_primary_type)
#  index_venues_on_neighborhood_name    (neighborhood_name)
#
class Venue < ApplicationRecord
  has_many(:venue_categories, :class_name => "VenueCategory", :foreign_key => "venue_id", :dependent => :destroy)

  has_many(:reviews, :class_name => "Review", :foreign_key => "venue_id", :dependent => :destroy)

  has_many(:categories, :through => :venue_categories, :source => :category, :class_name => "Category")

  has_many(:reviewers, :through => :reviews, :source => :reviewer, :class_name => "User")

  validates(:google_place_id, { :presence => true, :uniqueness => true })
  validates(:name, { :presence => true })

  def average_rating
    reviews.average(:rating)
  end

  def category_name_list
    categories.order(:name).pluck(:name).join(", ")
  end

  def sync_categories_from_google_types
    category_attributes = GooglePlaceCategoryMapper.category_attributes_for(google_primary_type, google_types)
    category_attributes.each do |attributes|
      category = Category.where({ :google_type => attributes.fetch(:google_type) }).first
      category ||= Category.new
      category.name = attributes.fetch(:name)
      category.google_type = attributes.fetch(:google_type)
      category.save!

      venue_category = VenueCategory.where({ :venue_id => id, :category_id => category.id }).first
      venue_category ||= VenueCategory.new
      venue_category.venue = self
      venue_category.category = category
      venue_category.save!
    end
  end

  def to_s
    name
  end
end
