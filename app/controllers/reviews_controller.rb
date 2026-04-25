class ReviewsController < ApplicationController
  before_action(:authenticate_user!)

  def create
    venue = Venue.where({ :id => params.fetch("venue_id") }).first!
    review = venue.reviews.where({ :reviewer_id => current_user.id }).first
    review ||= Review.new

    review.venue = venue
    review.reviewer = current_user
    review.rating = params.fetch("review", {}).fetch("rating", "0").to_i
    review.body = params.fetch("review", {}).fetch("body", "").to_s.strip

    if review.save
      redirect_to("/venues/#{venue.id}", { :notice => "Review was saved." })
    else
      redirect_to("/venues/#{venue.id}", { :alert => review.errors.full_messages.to_sentence })
    end
  end

  def destroy
    review = current_user.reviews.where({ :id => params.fetch("id") }).first!
    venue_id = review.venue_id
    review.destroy

    redirect_to("/venues/#{venue_id}", { :notice => "Review was deleted." })
  end
end
