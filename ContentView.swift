import SwiftUI
import MapKit
import CoreLocation

struct ContentView: View {
    @EnvironmentObject private var simulator: LocationSimulator
    @State private var latitude = "37.7749"
    @State private var longitude = "-122.4194"
    @State private var selectedPreset = "San Francisco"

    private let presets: [(name: String, latitude: Double, longitude: Double)] = [
        ("San Francisco", 37.7749, -122.4194),
        ("New York", 40.7128, -74.0060),
        ("London", 51.5072, -0.1276),
        ("Tokyo", 35.6762, 139.6503),
        ("Paris", 48.8566, 2.3522),
        ("Berlin", 52.5200, 13.4050)
    ]

    private var mapRegion: MKCoordinateRegion {
        let coordinate = simulator.displayedCoordinate
            ?? CLLocationCoordinate2D(latitude: 20, longitude: 0)
        return MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.04, blue: 0.09),
                         Color(red: 0.10, green: 0.035, blue: 0.20),
                         Color(red: 0.025, green: 0.04, blue: 0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    statusCard
                    mapCard
                    locationControls
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 28)
            }
        }
        .tint(Color(red: 0.35, green: 0.48, blue: 1.0))
        .alert("KITSUNE", isPresented: Binding(
            get: { simulator.errorMessage != nil },
            set: { if !$0 { simulator.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { simulator.errorMessage = nil }
        } message: {
            Text(simulator.errorMessage ?? "")
        }
    }

    private var header: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 17)
                    .fill(.white.opacity(0.08))
                    .frame(width: 58, height: 58)
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                    )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("KITSUNE")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .tracking(1.4)
                Text("S P O O F E R")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(3.2)
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
            Image(systemName: "location.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.cyan)
                .padding(13)
                .background(.white.opacity(0.07), in: Circle())
        }
        .padding(.vertical, 8)
    }

    private var statusCard: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(simulator.isSimulationActive ? Color.green : Color.orange)
                .frame(width: 9, height: 9)
            VStack(alignment: .leading, spacing: 3) {
                Text(simulator.isSimulationActive ? "SIMULATION ACTIVE" : "READY")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.1)
                Text(simulator.isSimulationActive
                     ? "Selected location is active inside KITSUNE."
                     : "Choose a location to preview it in this app.")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
            Text("LOCAL")
                .font(.system(size: 9, weight: .heavy))
                .tracking(1)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(.white.opacity(0.08), in: Capsule())
        }
        .padding(15)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.08)))
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("LOCATION PREVIEW")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.4)
                Spacer()
                Text("MAP")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.cyan)
            }

            Map(
                coordinateRegion: .constant(mapRegion),
                annotationItems: mapAnnotation
            ) { item in
                MapMarker(coordinate: item.coordinate, tint: .purple)
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(alignment: .bottomLeading) {
                if let coordinate = simulator.displayedCoordinate {
                    Text(String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .padding(8)
                        .background(.black.opacity(0.72), in: Capsule())
                        .padding(9)
                }
            }
        }
        .padding(14)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.08)))
    }

    private var locationControls: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SET LOCATION")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.4)

            VStack(alignment: .leading, spacing: 7) {
                Text("QUICK PRESETS")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.55))

                Menu {
                    ForEach(presets, id: \.name) { preset in
                        Button(preset.name) {
                            selectedPreset = preset.name
                            latitude = String(preset.latitude)
                            longitude = String(preset.longitude)
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedPreset)
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .padding(13)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                }
            }

            HStack(spacing: 10) {
                coordinateField(title: "LATITUDE", value: $latitude)
                coordinateField(title: "LONGITUDE", value: $longitude)
            }

            Button {
                guard let lat = Double(latitude), let lon = Double(longitude) else {
                    simulator.errorMessage = "Latitude and longitude must be numbers."
                    return
                }
                simulator.startSimulation(latitude: lat, longitude: lon)
            } label: {
                Label("Start in-app simulation", systemImage: "location.north.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        LinearGradient(colors: [Color.blue, Color.purple],
                                       startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 13)
                    )
            }
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                Button {
                    simulator.refreshLocation()
                } label: {
                    Label("My location", systemImage: "location")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    simulator.stopSimulation()
                } label: {
                    Label("Stop", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .font(.system(size: 12, weight: .semibold))
            .buttonStyle(.plain)
        }
        .padding(15)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.08)))
    }

    private func coordinateField(title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 9, weight: .bold))
                .tracking(1.1)
                .foregroundStyle(.white.opacity(0.55))
            TextField("0.00000", text: value)
                .keyboardType(.numbersAndPunctuation)
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .padding(12)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        VStack(spacing: 7) {
            Text("KITSUNE SPOOFER")
                .font(.system(size: 10, weight: .heavy))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.65))
            Text("Simulation is limited to this app. iOS does not allow a regular app to change GPS data for other apps.")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.48))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 12)
    }

    private var mapAnnotation: [MapPin] {
        guard let coordinate = simulator.displayedCoordinate else { return [] }
        return [MapPin(coordinate: coordinate)]
    }
}

private struct MapPin: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}
