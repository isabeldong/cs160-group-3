import MapKit
import SwiftUI

struct RouteMapView: View {
    @Environment(AppStore.self) private var store
    var stops: [Recipient]
    var shiftID: UUID

    @State private var selection: UUID?
    @State private var position: MapCameraPosition = .automatic

    var body: some View {
        Map(position: $position, selection: $selection) {
            if stops.count > 1 {
                MapPolyline(coordinates: stops.map(\.coordinate))
                    .stroke(Theme.accent.opacity(0.55),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [2, 8]))
            }
            ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                Annotation(stop.displayName, coordinate: stop.coordinate) {
                    StopNumber(number: index + 1,
                               report: store.latestReport(shiftID: shiftID, recipientID: stop.id),
                               size: selection == stop.id ? 46 : 34)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                        .animation(.spring(duration: 0.3), value: selection)
                }
                .tag(stop.id)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControls { MapCompass() }
        .overlay(alignment: .bottom) {
            if let id = selection, let index = stops.firstIndex(where: { $0.id == id }) {
                selectedCard(stops[index], number: index + 1)
                    .padding(12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Text("Tap a stop to see its instructions")
                    .font(.footnote.weight(.medium))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.regularMaterial, in: .capsule)
                    .padding(12)
            }
        }
        .animation(.smooth, value: selection)
    }

    private func selectedCard(_ stop: Recipient, number: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                StopNumber(number: number, report: store.latestReport(shiftID: shiftID, recipientID: stop.id))
                VStack(alignment: .leading, spacing: 2) {
                    Text(stop.displayName).font(.headline)
                    Text(stop.fullAddress).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
            }
            if stop.needsReview {
                Label("Notes disagree — open the stop to check", systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline.weight(.medium)).foregroundStyle(Theme.attention)
            } else if let headline = stop.headline {
                Text(headline).font(.subheadline).lineLimit(2)
            }
            NavigationLink(value: StopRef(shiftID: shiftID, recipientID: stop.id)) {
                Text("Open stop")
            }
            .buttonStyle(.bigPrimary)
        }
        .padding(14)
        .background(.regularMaterial, in: .rect(cornerRadius: Theme.radius))
    }
}
