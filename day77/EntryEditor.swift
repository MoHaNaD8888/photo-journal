import SwiftUI

struct EntryEditor: View {
    let image: Data
    let save: (Person) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var locationRequest = EntryLocationRequest()
    @State private var showSaveError = false

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                if let photo = UIImage(data: image) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Selected photo")
                }

                TextField("Name", text: $name)

                Section("Optional location") {
                    switch locationRequest.status {
                    case .idle, .unavailable:
                        Button("Add current location", action: locationRequest.start)
                        if locationRequest.status == .unavailable {
                            Text("Location unavailable. You can save without it.")
                        }
                    case .authorizing, .locating:
                        ProgressView("Requesting location")
                    case .available:
                        Label("Location added", systemImage: "location.fill")
                    }
                }
            }
            .navigationTitle("New entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        do {
                            try save(Person(name: trimmedName, image: image, location: locationRequest.location))
                            dismiss()
                        } catch {
                            showSaveError = true
                        }
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
            .alert("Entry could not be saved", isPresented: $showSaveError) {
                Button("OK", role: .cancel) {}
            }
        }
    }
}
