# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  admin                  :boolean          default(FALSE), not null
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string           not null
#  last_name              :string           not null
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
class User < ApplicationRecord
  devise(:database_authenticatable, :registerable, :recoverable, :rememberable, :validatable)

  has_many(:reviews, :class_name => "Review", :foreign_key => "reviewer_id", :dependent => :destroy)

  has_many(:reviewed_venues, :through => :reviews, :source => :venue, :class_name => "Venue")

  validates(:first_name, { :presence => true })
  validates(:last_name, { :presence => true })

  def to_s
    if first_name.present? && last_name.present?
      return "#{first_name} #{last_name.first}."
    end

    email
  end
end
