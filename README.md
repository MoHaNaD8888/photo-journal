# Photo Journal

Photo Journal is a SwiftUI iPhone and iPad project for saving a named photo with an optional map pin. It uses PhotosUI for photo selection, Core Location for a one-time location request, MapKit for the map, and Codable for local storage.

## Features

- Import a photo using the system picker, give it a name, and find it again in the alphabetical journal.
- Choose **Add current location** to request a map pin for that entry. You can save the photo if location is unavailable or permission is denied.
- Open a saved entry to see its photo and map pin, or **No location recorded** when the entry has no coordinates.
- Save entries in a local JSON file. Older entries using the `(0, 0)` placeholder open without a pin. Valid older coordinates are preserved.

## Screenshots

The journal contains fictional entries with generated landscape images.

| Journal list | Entry saved without a location |
| --- | --- |
| ![Photo Journal list showing the fictional Park Walk and Ridge Study entries](media/photo-journal-list.png) | ![Ridge Study with a fictional landscape and the message No location recorded](media/photo-journal-no-location.png) |

## Run and test

1. Open `day77.xcodeproj` in Xcode 27.2 or a compatible newer version.
2. Select the shared `day77` scheme and an installed iOS simulator. The app targets iOS 26.6 and later. Run with **⌘R**.
3. Add a fictional sample image to the simulator’s photo library. Import it, give it a name, and save without adding a location. Open the entry to see **No location recorded**. To exercise the map, add another entry using a simulated location.
4. Run **⌘U** for the Swift Testing suite. It covers save and reload, missing and invalid coordinates, legacy entries, and a valid new coordinate at `(0, 0)`.

The app preserves the imported photo bytes, which may include embedded image metadata. Use fictional images and simulated coordinates for demos.

All six regression tests passed on the iOS 27.0 simulator. Simulator checks also showed a saved pin after allowing location and the no-location state after denial. Basemap tiles were blank in the map capture.

## Course credit

This is my implementation of Paul Hudson’s **100 Days of SwiftUI** challenge. Day 77 introduces the photo journal and Day 78 adds the map. This version uses a separately written one-time location request and adds explicit opt-in, compatibility with earlier entries, and regression tests. [Day 77](https://www.hackingwithswift.com/100/swiftui/77), [Day 78](https://www.hackingwithswift.com/100/swiftui/78), [Course code license](https://www.hackingwithswift.com/license)
