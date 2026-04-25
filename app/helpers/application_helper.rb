module ApplicationHelper
  def google_maps_browser_key
    ENV.fetch("GOOGLE_MAPS_BROWSER_KEY", ENV.fetch("GOOGLE_MAPS_API_KEY", ENV.fetch("GMAP_API_KEY", "")))
  end

  def rating_stars(rating)
    rounded_rating = rating.to_f.round
    "★" * rounded_rating
  end

  def venue_rating_label(venue)
    average_rating = venue.average_rating
    return "No reviews" if average_rating.blank?

    "#{average_rating.round(1)} ★"
  end
end
