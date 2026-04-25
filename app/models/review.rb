# == Schema Information
#
# Table name: reviews
#
#  id          :bigint           not null, primary key
#  body        :text             not null
#  rating      :integer          not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  reviewer_id :bigint           not null
#  venue_id    :bigint           not null
#
# Indexes
#
#  index_reviews_on_reviewer_id               (reviewer_id)
#  index_reviews_on_venue_id                  (venue_id)
#  index_reviews_on_venue_id_and_reviewer_id  (venue_id,reviewer_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (reviewer_id => users.id)
#  fk_rails_...  (venue_id => venues.id)
#
class Review < ApplicationRecord
  belongs_to(:venue, :class_name => "Venue", :foreign_key => "venue_id", :counter_cache => true)

  belongs_to(:reviewer, :class_name => "User", :foreign_key => "reviewer_id")

  validates(:rating, { :presence => true, :numericality => { :only_integer => true, :greater_than_or_equal_to => 1, :less_than_or_equal_to => 5 } })
  validates(:body, { :presence => true })
  validates(:reviewer_id, { :uniqueness => { :scope => :venue_id } })

  def to_s
    "#{venue} by #{reviewer}"
  end
end
