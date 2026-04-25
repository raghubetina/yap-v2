# Yap

A Rails 8 rebuild of the Yap venue review target.

## Google Places

Venue creation uses the Google Places Autocomplete widget. Set one of these
environment variables before starting the server:

```bash
GOOGLE_MAPS_BROWSER_KEY=your_browser_key
```

The app also accepts `GOOGLE_MAPS_API_KEY` or `GMAP_API_KEY` as fallbacks.

All files are covered by the MIT license, see [LICENSE.txt](LICENSE.txt).
