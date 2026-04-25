class VenuesController < ApplicationController
  before_action(:authenticate_user!, { :only => [:new, :create, :edit, :update, :destroy] })
  before_action(:set_venue, { :only => [:show, :edit, :update, :destroy] })

  def index
    @query = params.fetch("query", "").to_s.strip
    @category_id = params.fetch("category_id", "").to_s.strip
    @neighborhood_name = params.fetch("neighborhood_name", "").to_s.strip

    @venues = Venue.includes(:categories, :reviews).order(:name)
    @venues = @venues.where("venues.name ILIKE :query OR venues.formatted_address ILIKE :query OR venues.description ILIKE :query", { :query => "%#{@query}%" }) if @query.present?
    @venues = @venues.joins(:venue_categories).where({ :venue_categories => { :category_id => @category_id } }) if @category_id.present?
    @venues = @venues.where({ :neighborhood_name => @neighborhood_name }) if @neighborhood_name.present?

    @categories = Category.order(:name)
    @neighborhood_names = Venue.where.not({ :neighborhood_name => [nil, ""] }).distinct.order(:neighborhood_name).pluck(:neighborhood_name)
    @map_markers = map_markers_for(@venues)
  end

  def show
    @review = review_for_current_user
    @reviews = @venue.reviews.includes(:reviewer).order({ :created_at => :desc })
    @map_markers = map_markers_for([@venue])
  end

  def new
    @venue = Venue.new
  end

  def edit
  end

  def create
    google_place_id = params.fetch("venue", {}).fetch("google_place_id", "").to_s.strip
    @venue = Venue.where({ :google_place_id => google_place_id }).first
    @venue ||= Venue.new

    assign_google_place_attributes(@venue)

    if @venue.save
      @venue.sync_categories_from_google_types
      redirect_to("/venues/#{@venue.id}", { :notice => "Venue was saved." })
    else
      render({ :template => "venues/new", :status => :unprocessable_content })
    end
  end

  def update
    venue_params = params.fetch("venue", {})
    @venue.description = venue_params.fetch("description", "").to_s.strip
    @venue.neighborhood_name = venue_params.fetch("neighborhood_name", "").to_s.strip

    if @venue.save
      redirect_to("/venues/#{@venue.id}", { :notice => "Venue was updated." })
    else
      render({ :template => "venues/edit", :status => :unprocessable_content })
    end
  end

  def destroy
    @venue.destroy
    redirect_to("/venues", { :notice => "Venue was deleted." })
  end

  private

  def set_venue
    @venue = Venue.where({ :id => params.fetch("id") }).first!
  end

  def assign_google_place_attributes(venue)
    venue_params = params.fetch("venue", {})
    address_components = parsed_json_array(venue_params.fetch("google_address_components_json", "[]"))

    venue.google_place_id = venue_params.fetch("google_place_id", "").to_s.strip
    venue.name = venue_params.fetch("name", "").to_s.strip
    venue.formatted_address = venue_params.fetch("formatted_address", "").to_s.strip
    venue.latitude = decimal_value(venue_params.fetch("latitude", ""))
    venue.longitude = decimal_value(venue_params.fetch("longitude", ""))
    venue.google_primary_type = venue_params.fetch("google_primary_type", "").to_s.strip
    venue.google_types = parsed_json_array(venue_params.fetch("google_types_json", "[]"))
    venue.google_address_components = address_components
    venue.google_attributions = parsed_json_array(venue_params.fetch("google_attributions_json", "[]"))
    venue.neighborhood_name = neighborhood_name_for(venue_params, address_components)
    venue.description = venue_params.fetch("description", "").to_s.strip
    venue.place_id_refreshed_at = Time.current
  end

  def decimal_value(raw_value)
    return nil if raw_value.to_s.strip.blank?

    BigDecimal(raw_value.to_s)
  rescue ArgumentError
    nil
  end

  def parsed_json_array(raw_value)
    parsed_value = JSON.parse(raw_value.to_s)
    return parsed_value if parsed_value.is_a?(Array)

    []
  rescue JSON::ParserError
    []
  end

  def neighborhood_name_for(venue_params, address_components)
    entered_neighborhood = venue_params.fetch("neighborhood_name", "").to_s.strip
    return entered_neighborhood if entered_neighborhood.present?

    neighborhood_from_components(address_components)
  end

  def neighborhood_from_components(address_components)
    ["neighborhood", "sublocality_level_1", "sublocality"].each do |target_type|
      address_components.each do |component|
        component_types = Array(component.fetch("types", []))
        next unless component_types.include?(target_type)

        component_name = component.fetch("longText", "").presence || component.fetch("shortText", "")
        return component_name.to_s.strip if component_name.present?
      end
    end

    ""
  end

  def review_for_current_user
    return Review.new unless user_signed_in?

    review = @venue.reviews.where({ :reviewer_id => current_user.id }).first
    review || Review.new
  end

  def map_markers_for(venues)
    venues.select { |venue| venue.latitude.present? && venue.longitude.present? }.map do |venue|
      {
        :lat => venue.latitude.to_f,
        :lng => venue.longitude.to_f,
        :title => venue.name,
        :url => "/venues/#{venue.id}",
        :address => venue.formatted_address.to_s
      }
    end
  end
end
