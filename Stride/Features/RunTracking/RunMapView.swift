import MapKit
import SwiftUI

/// A map that draws a run's route as a polyline and shows the user's location.
/// Reused for the live run (Phase 2) and the run detail screen (Phase 3).
///
/// The map tiles are the app's one and only network use; all run data is local.
struct RunMapView: View {
    /// Route coordinates, already decimated for smooth rendering.
    let coordinates: [CLLocationCoordinate2D]
    /// Whether to show the live user-location marker (off for static detail maps).
    let showsUserLocation: Bool

    @State private var cameraPosition: MapCameraPosition

    init(coordinates: [CLLocationCoordinate2D], showsUserLocation: Bool = true) {
        self.coordinates = coordinates
        self.showsUserLocation = showsUserLocation
        // Follow the user on the live map; fit the whole route on a static map.
        _cameraPosition = State(initialValue: showsUserLocation ? .userLocation(fallback: .automatic) : .automatic)
    }

    var body: some View {
        Map(position: $cameraPosition) {
            if showsUserLocation {
                UserAnnotation()
            }
            if coordinates.count >= 2 {
                MapPolyline(coordinates: coordinates)
                    .stroke(
                        StrideColor.accent,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
                    )
            }
        }
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .overlay(alignment: .bottomTrailing) {
            recenterButton
        }
        .accessibilityLabel("Route map")
    }

    private var recenterButton: some View {
        Button {
            withAnimation {
                cameraPosition = fittedCamera
            }
        } label: {
            Image(systemName: "location.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(.tint)
                .frame(minWidth: Metrics.minTapTarget, minHeight: Metrics.minTapTarget)
                .background(.regularMaterial, in: Circle())
        }
        .padding(Spacing.md)
        .accessibilityLabel("Recenter map")
    }

    /// Re-follow the user when tracking; otherwise fit the whole route.
    private var fittedCamera: MapCameraPosition {
        showsUserLocation ? .userLocation(fallback: .automatic) : .automatic
    }
}

#Preview {
    RunMapView(coordinates: SyntheticRoute.demoRun().map(\.coordinate))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding()
}
