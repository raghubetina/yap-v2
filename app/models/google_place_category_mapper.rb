class GooglePlaceCategoryMapper
  IGNORED_TYPES = [
    "establishment",
    "food",
    "geocode",
    "point_of_interest",
    "political",
    "premise",
    "street_address"
  ].freeze

  LABELS_BY_TYPE = {
    "american_restaurant" => "American",
    "art_gallery" => "Art Galleries",
    "bakery" => "Bakeries",
    "bar" => "Bars",
    "book_store" => "Bookstores",
    "breakfast_restaurant" => "Breakfast",
    "brunch_restaurant" => "Brunch",
    "cafe" => "Cafes",
    "coffee_shop" => "Coffee",
    "concert_hall" => "Concert Halls",
    "deli" => "Delis",
    "dessert_restaurant" => "Dessert",
    "fast_food_restaurant" => "Fast Food",
    "fine_dining_restaurant" => "Fine Dining",
    "french_restaurant" => "French",
    "hamburger_restaurant" => "Burgers",
    "ice_cream_shop" => "Ice Cream",
    "indian_restaurant" => "Indian",
    "italian_restaurant" => "Italian",
    "japanese_restaurant" => "Japanese",
    "korean_restaurant" => "Korean",
    "mexican_restaurant" => "Mexican",
    "museum" => "Museums",
    "park" => "Parks",
    "pizza_restaurant" => "Pizza",
    "ramen_restaurant" => "Ramen",
    "restaurant" => "Restaurants",
    "sandwich_shop" => "Sandwiches",
    "seafood_restaurant" => "Seafood",
    "steak_house" => "Steakhouses",
    "sushi_restaurant" => "Sushi",
    "thai_restaurant" => "Thai",
    "vegan_restaurant" => "Vegan",
    "vegetarian_restaurant" => "Vegetarian",
    "wine_bar" => "Wine Bars"
  }.freeze

  def self.category_attributes_for(primary_type, types)
    ordered_types = [primary_type].concat(Array(types)).compact.uniq
    relevant_types = ordered_types.reject { |google_type| IGNORED_TYPES.include?(google_type) }

    relevant_types.first(4).map do |google_type|
      {
        :google_type => google_type,
        :name => LABELS_BY_TYPE.fetch(google_type, google_type.tr("_", " ").titleize)
      }
    end
  end
end
