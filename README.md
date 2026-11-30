# Rice-Secure (UI prototype)

Mobile app prototype for booking rice drying and storage facilities.
**Sample data only**: there is no database or network access. State lives in
memory and resets when the app restarts.

## Run

```
flutter pub get
flutter run
```

## Where things are

- `lib/theme.dart`: colours, typography, button/nav/snackbar themes
- `lib/widgets/common.dart`: shared components (cards, pills, logo, QR pass visuals)
- `lib/sample_data.dart`: all sample facilities and bookings
- `lib/models.dart`: `Facility`, `Booking`, fee rules
- `lib/screens/`: login, home, facilities, bookings

## Design

"Paddy & paper": warm rice-paper background, deep forest green, grain-gold accents.
Fonts are bundled (DM Serif Display for headings, Lato for body), so no internet is
needed at runtime. Licences are in `assets/fonts/`.
