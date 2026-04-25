import { Controller } from "@hotwired/stimulus"
import { loadGoogleMaps } from "google_maps_loader"

const ignoredTypes = [
  "establishment",
  "food",
  "geocode",
  "point_of_interest",
  "political",
  "premise",
  "street_address",
]

const labelsByType = {
  american_restaurant: "American",
  art_gallery: "Art Galleries",
  bakery: "Bakeries",
  bar: "Bars",
  book_store: "Bookstores",
  breakfast_restaurant: "Breakfast",
  brunch_restaurant: "Brunch",
  cafe: "Cafes",
  coffee_shop: "Coffee",
  concert_hall: "Concert Halls",
  deli: "Delis",
  dessert_restaurant: "Dessert",
  fast_food_restaurant: "Fast Food",
  fine_dining_restaurant: "Fine Dining",
  french_restaurant: "French",
  hamburger_restaurant: "Burgers",
  ice_cream_shop: "Ice Cream",
  indian_restaurant: "Indian",
  italian_restaurant: "Italian",
  japanese_restaurant: "Japanese",
  korean_restaurant: "Korean",
  mexican_restaurant: "Mexican",
  museum: "Museums",
  park: "Parks",
  pizza_restaurant: "Pizza",
  ramen_restaurant: "Ramen",
  restaurant: "Restaurants",
  sandwich_shop: "Sandwiches",
  seafood_restaurant: "Seafood",
  steak_house: "Steakhouses",
  sushi_restaurant: "Sushi",
  thai_restaurant: "Thai",
  vegan_restaurant: "Vegan",
  vegetarian_restaurant: "Vegetarian",
  wine_bar: "Wine Bars",
}

export default class extends Controller {
  static targets = [
    "host",
    "status",
    "summary",
    "submit",
    "googlePlaceId",
    "name",
    "formattedAddress",
    "latitude",
    "longitude",
    "googlePrimaryType",
    "googleTypesJson",
    "googleAddressComponentsJson",
    "googleAttributionsJson",
    "neighborhoodName",
  ]

  static values = {
    apiKey: String,
  }

  connect() {
    this.selectPlace = this.selectPlace.bind(this)
    this.submitTarget.disabled = this.googlePlaceIdTarget.value.trim() === ""
    this.initializeAutocomplete()
  }

  disconnect() {
    if (this.autocompleteElement) {
      this.autocompleteElement.removeEventListener("gmp-select", this.selectPlace)
    }
  }

  async initializeAutocomplete() {
    if (!this.apiKeyValue) {
      this.setStatus("Google Maps key is missing.")
      return
    }

    try {
      const google = await loadGoogleMaps(this.apiKeyValue)
      await google.maps.importLibrary("places")

      this.autocompleteElement = new google.maps.places.PlaceAutocompleteElement({})
      this.autocompleteElement.placeholder = "Search for a venue"
      this.autocompleteElement.includedRegionCodes = ["us"]
      this.autocompleteElement.addEventListener("gmp-select", this.selectPlace)
      this.hostTarget.replaceChildren(this.autocompleteElement)
      this.setStatus("")
    } catch (error) {
      this.setStatus(error.message)
    }
  }

  async selectPlace(event) {
    this.setStatus("Loading venue details...")
    this.submitTarget.disabled = true

    try {
      const place = event.placePrediction.toPlace()
      await place.fetchFields({
        fields: [
          "id",
          "displayName",
          "formattedAddress",
          "location",
          "addressComponents",
          "primaryType",
          "types",
          "attributions",
        ],
      })

      this.writePlaceFields(place)
      this.submitTarget.disabled = false
      this.setStatus("")
    } catch (error) {
      this.setStatus(error.message)
    }
  }

  writePlaceFields(place) {
    const placeJson = place.toJSON()
    const location = place.location || placeJson.location || {}
    const coordinates = typeof location.toJSON === "function" ? location.toJSON() : location
    const addressComponents = this.addressComponentsFor(place.addressComponents || placeJson.addressComponents || [])
    const googleTypes = Array.from(place.types || placeJson.types || [])
    const attributions = this.attributionsFor(place.attributions || placeJson.attributions || [])
    const neighborhoodName = this.neighborhoodFrom(addressComponents)

    this.googlePlaceIdTarget.value = place.id || placeJson.id || ""
    this.nameTarget.value = place.displayName || placeJson.displayName || ""
    this.formattedAddressTarget.value = place.formattedAddress || placeJson.formattedAddress || ""
    this.latitudeTarget.value = coordinates.lat || ""
    this.longitudeTarget.value = coordinates.lng || ""
    this.googlePrimaryTypeTarget.value = place.primaryType || placeJson.primaryType || ""
    this.googleTypesJsonTarget.value = JSON.stringify(googleTypes)
    this.googleAddressComponentsJsonTarget.value = JSON.stringify(addressComponents)
    this.googleAttributionsJsonTarget.value = JSON.stringify(attributions)
    this.neighborhoodNameTarget.value = neighborhoodName

    this.summaryTarget.hidden = false
    this.summaryTarget.innerHTML = this.summaryHtml({
      name: this.nameTarget.value,
      address: this.formattedAddressTarget.value,
      neighborhood: neighborhoodName,
      categories: this.categoryLabelsFor(this.googlePrimaryTypeTarget.value, googleTypes),
    })
  }

  addressComponentsFor(addressComponents) {
    return Array.from(addressComponents).map((component) => {
      return {
        longText: component.longText || "",
        shortText: component.shortText || "",
        types: Array.from(component.types || []),
      }
    })
  }

  attributionsFor(attributions) {
    return Array.from(attributions).map((attribution) => {
      return {
        provider: attribution.provider || "",
        providerURI: attribution.providerURI || "",
      }
    })
  }

  neighborhoodFrom(addressComponents) {
    const preferredTypes = ["neighborhood", "sublocality_level_1", "sublocality"]

    for (const preferredType of preferredTypes) {
      const component = addressComponents.find((candidate) => candidate.types.includes(preferredType))

      if (component) {
        return component.longText || component.shortText || ""
      }
    }

    return ""
  }

  categoryLabelsFor(primaryType, googleTypes) {
    const orderedTypes = [primaryType, ...googleTypes].filter(Boolean)
    const uniqueTypes = Array.from(new Set(orderedTypes))

    return uniqueTypes
      .filter((googleType) => !ignoredTypes.includes(googleType))
      .slice(0, 4)
      .map((googleType) => labelsByType[googleType] || this.titleize(googleType))
  }

  titleize(value) {
    return value
      .split("_")
      .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
      .join(" ")
  }

  summaryHtml(details) {
    const categories = details.categories.length > 0 ? details.categories.join(", ") : "Uncategorized"
    const neighborhood = details.neighborhood || "No neighborhood from Google"

    return `
      <strong>${this.escapeHtml(details.name)}</strong>
      <span>${this.escapeHtml(details.address)}</span>
      <span>${this.escapeHtml(neighborhood)}</span>
      <span>${this.escapeHtml(categories)}</span>
    `
  }

  escapeHtml(value) {
    return value.replace(/[&<>"']/g, (character) => {
      return {
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        "\"": "&quot;",
        "'": "&#039;",
      }[character]
    })
  }

  setStatus(message) {
    this.statusTarget.textContent = message
  }
}
