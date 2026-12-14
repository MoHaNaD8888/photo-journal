import MapKit
import SwiftUI

struct DetailView: View {
    let person: Person

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let photo = UIImage(data: person.image) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Journal photo")
                }

                if let location = person.location {
                    Map(initialPosition: .region(MKCoordinateRegion(
                        center: location.coordinate,
                        latitudinalMeters: 1000,
                        longitudinalMeters: 1000
                    ))) {
                        Marker("Saved location", coordinate: location.coordinate)
                    }
                    .frame(height: 280)
                    .accessibilityIdentifier("saved-location-map")
                } else {
                    Label("No location recorded", systemImage: "location.slash")
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(person.name)
    }
}
