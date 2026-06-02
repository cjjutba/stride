import CoreLocation
import Foundation

/// One parsed GPX point.
struct GPXPoint: Equatable {
    let coordinate: CLLocationCoordinate2D
    let elevation: Double?
    let time: Date?

    static func == (lhs: GPXPoint, rhs: GPXPoint) -> Bool {
        lhs.coordinate.latitude == rhs.coordinate.latitude
            && lhs.coordinate.longitude == rhs.coordinate.longitude
            && lhs.elevation == rhs.elevation
            && lhs.time == rhs.time
    }
}

/// Minimal GPX reader for the simulated-run test fixtures. Parses `<trkpt>` and
/// `<wpt>` elements (lat/lon attributes, optional `<ele>` and `<time>`). Phase 2.2
/// uses this to drive a replay `LocationProviding` for headless UI tests.
enum GPXRoute {
    static func points(from data: Data) -> [GPXPoint] {
        let delegate = GPXParserDelegate()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.parse()
        return delegate.points
    }

    static func points(resource: String, in bundle: Bundle) -> [GPXPoint] {
        guard let url = bundle.url(forResource: resource, withExtension: "gpx"),
              let data = try? Data(contentsOf: url)
        else { return [] }
        return points(from: data)
    }
}

private final class GPXParserDelegate: NSObject, XMLParserDelegate {
    private(set) var points: [GPXPoint] = []
    private let isoFormatter = ISO8601DateFormatter()
    private var elementText = ""
    private var latitude: Double?
    private var longitude: Double?
    private var elevation: Double?
    private var time: Date?

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName: String?,
        attributes attributeDict: [String: String]
    ) {
        elementText = ""
        if elementName == "trkpt" || elementName == "wpt" {
            latitude = attributeDict["lat"].flatMap(Double.init)
            longitude = attributeDict["lon"].flatMap(Double.init)
            elevation = nil
            time = nil
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        elementText += string
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName: String?
    ) {
        let trimmed = elementText.trimmingCharacters(in: .whitespacesAndNewlines)
        switch elementName {
        case "ele":
            elevation = Double(trimmed)
        case "time":
            time = isoFormatter.date(from: trimmed)
        case "trkpt", "wpt":
            if let latitude, let longitude {
                points.append(GPXPoint(
                    coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                    elevation: elevation,
                    time: time
                ))
            }
        default:
            break
        }
    }
}
