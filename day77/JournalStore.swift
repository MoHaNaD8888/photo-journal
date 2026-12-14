import Foundation

struct JournalStore {
    var file: URL = URL.documentsDirectory.appending(path: "persons")

    func load() throws -> [Person] {
        do {
            let data = try Data(contentsOf: file)
            return try JSONDecoder().decode([Person].self, from: data)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return []
        }
    }

    func save(_ people: [Person]) throws {
        try JSONEncoder().encode(people).write(to: file, options: .atomic)
    }
}
