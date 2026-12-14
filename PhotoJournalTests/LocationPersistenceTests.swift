import Foundation
import Testing
@testable import day77

@MainActor
struct LocationPersistenceTests {
    @Test
    func entryWithoutLocationSurvivesSaveAndReload() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = JournalStore(file: folder.appending(path: "persons"))
        #expect(try store.load().isEmpty)
        let entry = Person(name: "Example Entry", image: Data([0, 1]), location: nil)
        try store.save([entry])
        let saved = try #require(store.load().first)
        #expect(saved.id == entry.id)
        #expect(saved.name == entry.name)
        #expect(saved.image == entry.image)
        #expect(saved.location == nil)
    }

    @Test
    func newEntryAtZeroCoordinatesKeepsItsLocation() throws {
        let location = try #require(Person.Location(latitude: 0, longitude: 0))
        let original = Person(name: "Example Entry", image: Data(), location: location)
        let restored = try JSONDecoder().decode(Person.self, from: JSONEncoder().encode(original))
        #expect(restored.location == location)
    }

    @Test
    func legacyPlaceholderDecodesWithoutLocation() throws {
        let restored = try legacyEntry(latitude: 0, longitude: 0)
        #expect(restored.location == nil)
    }

    @Test
    func legacyValidLocationIsPreserved() throws {
        let restored = try legacyEntry(latitude: 0, longitude: 37.5)
        #expect(restored.location == Person.Location(latitude: 0, longitude: 37.5))
    }

    @Test
    func legacyInvalidOrPartialLocationDecodesWithoutLocation() throws {
        #expect(try legacyEntry(latitude: 95, longitude: 10).location == nil)
        #expect(try legacyEntry(latitude: 10, longitude: nil).location == nil)
    }

    @Test
    func invalidModernCoordinatesAreRejected() {
        #expect(Person.Location(latitude: 91, longitude: 0) == nil)
        #expect(Person.Location(latitude: 0, longitude: -181) == nil)
        #expect(Person.Location(latitude: .nan, longitude: 10) == nil)
    }

    private func legacyEntry(latitude: Double, longitude: Double?) throws -> Person {
        var data: [String: Any] = ["id": UUID().uuidString, "name": "Example Entry", "image": "", "latitude": latitude]
        data["longitude"] = longitude
        return try JSONDecoder().decode(Person.self, from: JSONSerialization.data(withJSONObject: data))
    }
}
