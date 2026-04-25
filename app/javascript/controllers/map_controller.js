import { Controller } from "@hotwired/stimulus"
import { loadGoogleMaps } from "google_maps_loader"

export default class extends Controller {
  static values = {
    apiKey: String,
    markers: Array,
  }

  async connect() {
    if (!this.apiKeyValue || this.markersValue.length === 0) {
      this.element.classList.add("map-empty")
      return
    }

    try {
      const google = await loadGoogleMaps(this.apiKeyValue)
      await google.maps.importLibrary("maps")

      const center = {
        lat: this.markersValue[0].lat,
        lng: this.markersValue[0].lng,
      }

      const map = new google.maps.Map(this.element, {
        center: center,
        zoom: 14,
        mapTypeControl: false,
        streetViewControl: false,
        fullscreenControl: false,
      })

      const bounds = new google.maps.LatLngBounds()

      this.markersValue.forEach((markerDetails) => {
        const position = {
          lat: markerDetails.lat,
          lng: markerDetails.lng,
        }

        const marker = new google.maps.Marker({
          map: map,
          position: position,
          title: markerDetails.title,
        })

        marker.addListener("click", () => {
          if (markerDetails.url) {
            window.location.href = markerDetails.url
          }
        })

        bounds.extend(position)
      })

      if (this.markersValue.length > 1) {
        map.fitBounds(bounds)
      }
    } catch (error) {
      this.element.classList.add("map-empty")
      this.element.textContent = error.message
    }
  }
}
