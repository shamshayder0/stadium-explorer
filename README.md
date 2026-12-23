# Stadium Explorer

Flutter football leagues and stadium explorer.

## Run

```bash
flutter pub get
flutter run -d chrome
```

For Android platform files, if this project folder does not already contain `android/`, run once:

```bash
flutter create --platforms=android .
```

## English Premier League

The app now performs a fallback lookup for TheSportsDB league ID `4328` (English Premier League) if the country league search omits it. The league badge is read from the API response when available.

## Image and data availability

League badges, team badges, and stadium images are read from the API / image lookup services when available. Stadium capacity and descriptions are not guaranteed for every venue because source databases may not publish those fields. The app should not invent missing values.


## Stadium image fallback

The app first uses `strStadiumThumb` from TheSportsDB. If that URL is missing
or fails to load, `StadiumImageService` uses a verified Wikimedia Commons
image URL for selected well-known grounds (including Spotify Camp Nou,
Santiago Bernabéu, San Mamés, Anfield, Emirates Stadium, Etihad Stadium,
Stamford Bridge, Old Trafford and Tottenham Hotspur Stadium). For other
stadiums it searches Wikimedia Commons using the stadium name and country.
Image credits and license labels are displayed where the detail screen shows
photo attribution. Internet access is required for remote images.

The team list is enriched with `lookupteam.php` so detailed stadium fields
are used when available. Missing capacity values remain unavailable rather
than being guessed.
