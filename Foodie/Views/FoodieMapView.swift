import SwiftUI
import MapKit

struct FoodieMapView: View {
    @ObservedObject var viewModel: PlacesViewModel

    var body: some View {
        Map(position: $viewModel.cameraPosition, selection: .constant(nil)) {
            ForEach(viewModel.visiblePlaces) { place in
                Annotation(place.name, coordinate: place.coordinate) {
                    Button {
                        viewModel.select(place)
                    } label: {
                        PricePinView(
                            place: place,
                            isSelected: viewModel.selectedPlace?.id == place.id
                        )
                    }
                    .buttonStyle(.plain)
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
        .mapControls {
            MapCompass()
            MapUserLocationButton()
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            viewModel.mapCameraDidChange(to: context.region)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}
