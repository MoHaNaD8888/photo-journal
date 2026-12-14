import CoreLocation
import Foundation

struct Person: Identifiable, Codable {
    struct Location: Codable, Equatable {
        let latitude: Double
        let longitude: Double

        var coordinate: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }

        init?(latitude: Double, longitude: Double) {
            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            guard latitude.isFinite, longitude.isFinite,
                  CLLocationCoordinate2DIsValid(coordinate) else { return nil }
            self.latitude = latitude
            self.longitude = longitude
        }

        private enum CodingKeys: String, CodingKey {
            case latitude, longitude
        }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            let latitude = try values.decode(Double.self, forKey: .latitude)
            let longitude = try values.decode(Double.self, forKey: .longitude)
            guard let location = Self(latitude: latitude, longitude: longitude) else {
                throw DecodingError.dataCorruptedError(
                    forKey: .latitude, in: values, debugDescription: "Invalid coordinate."
                )
            }
            self = location
        }
    }

    let id: UUID
    let name: String
    let image: Data
    let location: Location?

    init(id: UUID = UUID(), name: String, image: Data, location: Location?) {
        self.id = id
        self.name = name
        self.image = image
        self.location = location
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, image, location, latitude, longitude
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(UUID.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        image = try values.decode(Data.self, forKey: .image)

        if values.contains(.location) {
            location = try values.decodeIfPresent(Location.self, forKey: .location)
        } else if let latitude = try values.decodeIfPresent(Double.self, forKey: .latitude),
                  let longitude = try values.decodeIfPresent(Double.self, forKey: .longitude),
                  latitude != 0 || longitude != 0 {
            location = Location(latitude: latitude, longitude: longitude)
        } else {
            location = nil
        }
    }

    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(id, forKey: .id)
        try values.encode(name, forKey: .name)
        try values.encode(image, forKey: .image)
        try values.encode(location, forKey: .location)
    }
}
