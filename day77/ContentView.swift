import PhotosUI
import SwiftUI

struct ContentView: View {
    private struct DraftPhoto: Identifiable {
        let id = UUID()
        let data: Data
    }

    @State private var selection: PhotosPickerItem?
    @State private var draft: DraftPhoto?
    @State private var people: [Person] = []
    @State private var hasLoaded = false
    @State private var errorMessage: String?
    private let store = JournalStore()

    var body: some View {
        NavigationStack {
            List {
                PhotosPicker("Choose a photo", selection: $selection, matching: .images)
                    .disabled(!hasLoaded)

                ForEach(people.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }) { person in
                    NavigationLink {
                        DetailView(person: person)
                    } label: {
                        HStack {
                            if let photo = UIImage(data: person.image) {
                                Image(uiImage: photo)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 44, height: 44)
                                    .clipped()
                                    .accessibilityHidden(true)
                            }
                            Text(person.name)
                        }
                    }
                }
            }
            .navigationTitle("Photo Journal")
            .task {
                guard !hasLoaded else { return }
                do {
                    people = try store.load()
                    hasLoaded = true
                } catch {
                    errorMessage = "The saved journal could not be opened."
                }
            }
            .task(id: selection) {
                guard let selection else { return }
                do {
                    guard let data = try await selection.loadTransferable(type: Data.self),
                          UIImage(data: data) != nil else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    guard !Task.isCancelled else { return }
                    draft = DraftPhoto(data: data)
                } catch {
                    guard !Task.isCancelled else { return }
                    errorMessage = "This photo could not be opened."
                }
                self.selection = nil
            }
            .sheet(item: $draft) { photo in
                EntryEditor(image: photo.data) { person in
                    let updated = people + [person]
                    try store.save(updated)
                    people = updated
                }
            }
            .alert("Photo Journal", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
}
