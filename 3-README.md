# Tal3etna · طلعتنا

An Arabic-first Flutter app that splits a restaurant bill by what each person actually ordered, so nobody does the math at the table.

<p align="center">
  <img src="screenshot-01.jpg" width="230" alt="Step 1: who is with us" />
  <img src="screenshot-02.jpg" width="230" alt="Step 2: price each item" />
  <img src="screenshot-03.jpg" width="230" alt="Step 3: summary of who pays what" />
</p>

## Features

- Three-step flow: add the people, price the items, read the summary
- Each person gets their own order list, with quantity per item
- Unit price times quantity per line, added up per person
- Bill details page with each person's share and one tap to share the summary
- Saved bills list with restaurant name, total, headcount and date
- Saved restaurants for the places you order from often
- Account page: display name, saved restaurants count, completed bills, friends list
- Full Arabic RTL interface with a warm light theme

## Built with

| Area | Choice |
| :--- | :--- |
| State | `flutter_riverpod` |
| Routing | `go_router` |
| Local storage | `hive` / `hive_flutter`, so it works offline |
| UI | Material 3, `google_fonts`, `intl` for Arabic dates and numbers |
| Sharing | `share_plus` |
| Images | `image_picker` |
| IDs | `uuid` |

## Project layout

```
lib/
├── core/            # theme, constants, helpers
├── features/        # bills, home, profile, restaurants, settings
├── shared/          # reusable widgets
└── main.dart
```

## Run it

```bash
git clone https://github.com/MahmoudSolimanf74/tal3tna.git
cd tal3tna
flutter pub get
flutter run
```

## Status

Working Android prototype. All data stays on the device; there is no backend yet.

## Screenshots

| Saved bills | Bill details | Account |
| :---: | :---: | :---: |
| <img src="screenshot-04.jpg" width="200" /> | <img src="screenshot-05.jpg" width="200" /> | <img src="screenshot-06.jpg" width="200" /> |

## Contact

Mahmoud Soliman · MahmoudSolimanf74@gmail.com
