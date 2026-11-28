# My changes (Part 1, item 2 table)

| # | Type | What changed | Widget / class used | File |
|---|------|--------------|---------------------|------|
| 1 | Visual | Teal colour theme, light green background, centred teal app bar | `ThemeData`, `ColorScheme.fromSeed`, `AppBarTheme` | lib/main.dart |
| 2 | Visual | Room cards: white rounded cards with a soft shadow | `AnimatedContainer` + `BoxDecoration` (`borderRadius`, `boxShadow`) | lib/room_list_screen.dart |
| 3 | Visual | A different icon for each room type, shown in a coloured circle | `CircleAvatar`, `Icon` | lib/room_list_screen.dart |
| 4 | Animation | Tapping a room card smoothly changes its colour, border and width | `AnimatedContainer` | lib/room_list_screen.dart |
| 5 | Animation | Check-in text fades when a date is picked | `AnimatedSwitcher` | lib/booking_form_screen.dart |
