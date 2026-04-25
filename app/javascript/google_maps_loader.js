const callbackName = "__yapGoogleMapsReady"

let googleMapsPromise = null

export function loadGoogleMaps(apiKey) {
  if (window.google && window.google.maps && window.google.maps.importLibrary) {
    return Promise.resolve(window.google)
  }

  if (googleMapsPromise) {
    return googleMapsPromise
  }

  googleMapsPromise = new Promise((resolve, reject) => {
    window[callbackName] = () => {
      resolve(window.google)
    }

    const script = document.createElement("script")
    script.async = true
    script.src = `https://maps.googleapis.com/maps/api/js?key=${encodeURIComponent(apiKey)}&v=weekly&libraries=places,marker&loading=async&callback=${callbackName}`
    script.onerror = () => {
      reject(new Error("Google Maps could not load."))
    }

    document.head.appendChild(script)
  })

  return googleMapsPromise
}
