import CoreLocation
import SwiftUI
import MapKit

class Coordinator: NSObject, MKMapViewDelegate, UIContextMenuInteractionDelegate {
    @AppStorage("latest_time_storage", store: UserDefaults(suiteName: "group.DBJQ6YJG82.com.rightdevllc.weather")) var latest_time_storage: Int = 0
    @AppStorage("tile", store: UserDefaults(suiteName: "group.DBJQ6YJG82.com.rightdevllc.weather")) var tile: String = ""
    private var lastLocation: CLLocationCoordinate2D?
    private var lastPoint: CGPoint?
    var parent: RadarMapView


    init(_ parent: RadarMapView) {
        self.parent = parent
    }
    
    // Create the context menu
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        // Convert the touch location into map coordinates
        let coordinate = parent.mapView.convert(location, toCoordinateFrom: parent.mapView)
        print(coordinate)
        let coordinateString = getCoordinateString(from: coordinate)

        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            // Define the actions for the context menu
            let option1 = UIAction(title: "Save", image: UIImage(systemName: "star")) { _ in
                print("Save Location")
                print("coordinateString: \(coordinateString)")
                var array = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? []
                array.append(coordinateString)
                UserDefaults.standard.set(array, forKey: "savedLocations")
                UserDefaults.standard.set(coordinateString, forKey: "selectedLocation")
                UserDefaults.standard.set(false, forKey: "radarSheet")
                self.saveCoordinate(self.convertStringToCoordinate(coordinateString) ?? CLLocationCoordinate2D(latitude: 42.167, longitude: -92.015))

            }
            
            let option2 = UIAction(title: "View", image: UIImage(systemName: "heart")) { _ in
                print("View Weather")
                UserDefaults.standard.set(coordinateString, forKey: "selectedLocation")
                UserDefaults.standard.set(false, forKey: "radarSheet")
                self.saveCoordinate(self.convertStringToCoordinate(coordinateString) ?? CLLocationCoordinate2D(latitude: 42.167, longitude: -92.015))

            }
            
            let cancel = UIAction(title: "Cancel", image: UIImage(systemName: "xmark"), attributes: .destructive) { _ in
                print("Cancel selected")
            }
            
            // Return the menu with the actions
            return UIMenu(title: "Save or View", children: [option1, option2, cancel])
        }
    }
    
    func convertStringToCoordinate(_ coordinateString: String) -> CLLocationCoordinate2D? {
        // Split the string into components based on the comma
        let components = coordinateString.split(separator: ",")
        
        // Ensure we have exactly two components (latitude and longitude)
        guard components.count == 2,
              let latitude = Double(components[0].trimmingCharacters(in: .whitespaces)),
              let longitude = Double(components[1].trimmingCharacters(in: .whitespaces)) else {
            return nil
        }
        
        // Return the CLLocationCoordinate2D object
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    func saveCoordinate(_ coordinate: CLLocationCoordinate2D) {
        let defaults = UserDefaults.standard
        let coordinateDict: [String: Double] = ["latitude": coordinate.latitude, "longitude": coordinate.longitude]
        defaults.set(coordinateDict, forKey: "savedCoordinate")
    }
    
    func getCoordinateString(from coordinate: CLLocationCoordinate2D) -> String {
        let latitude = coordinate.latitude
        let longitude = coordinate.longitude
        return "\(latitude), \(longitude)"
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
                if let tileOverlay = overlay as? MKTileOverlay {
                    return MKTileOverlayRenderer(overlay: tileOverlay)
                }
                return MKOverlayRenderer(overlay: overlay)
            }

    
    func getClosestTown(from coordinate: CLLocationCoordinate2D, completion: @escaping (String?) -> Void) {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let geocoder = CLGeocoder()
        
        geocoder.reverseGeocodeLocation(location) { (placemarks, error) in
            if let error = error {
                print("Reverse geocoding failed with error: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            // Extract the locality (town/city) from the placemark
            if let placemark = placemarks?.first {
                // Try to get the locality (city or town name)
                if let town = placemark.locality {
                    completion(town)
                } else if let name = placemark.name {
                    // If locality is not available, fall back to a more general name
                    completion(name)
                } else {
                    completion(nil)
                }
            } else {
                completion(nil)
            }
        }
    }
    
  
    func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
        //print("region changed")
        _ = mapView.region
        let coordinateRegion = MKCoordinateRegion(center: mapView.region.center, span: mapView.region.span)
        mapView.setRegion(coordinateRegion, animated: true)
        //print(mapView.region.span)
        _ = mapView.calculateTileCoordinates(z: getZoomLevel(mapView: mapView))
        let tileUrl = "https://tilecache.rainviewer.com/v2/radar/\(latest_time_storage)/256/\(getZoomLevelInt(mapView: mapView))/\(coordinateRegion.center.latitude)/\(coordinateRegion.center.longitude)/7/1_1.png"
        tile = tileUrl
        //print ("span: \(getCoordinateSpan(zoomLevel: getZoomLevel(mapView: mapView), mapView: mapView))")
        //print(getZoomLevel(mapView: mapView))
        //print(tileUrl)
    }
    func getZoomLevel(mapView: MKMapView) -> Double {
        let region = mapView.region
        let span = region.span
        // Calculate the zoom level
        let zoomLevel = log2(360 * (Double(mapView.frame.size.width) / 256) / span.longitudeDelta)
        return zoomLevel
    }
    
    func getZoomLevelInt(mapView: MKMapView) -> Int {
        let region = mapView.region
        let span = region.span
        // Calculate the zoom level
        let zoomLevel = log2(360 * (Double(mapView.frame.size.width) / 256) / span.longitudeDelta)
        return Int(round(zoomLevel))
    }
    func getCoordinateSpan(zoomLevel: Double, mapView: MKMapView) -> (Int, CGFloat) {
        let frameSize = Double(mapView.frame.size.width)
        let longitudeDelta = 360 / pow(2, 7) * (256 / frameSize)
        _ = MKCoordinateSpan(latitudeDelta: longitudeDelta, longitudeDelta: longitudeDelta)
        //print("span\(span)")
        //
        
        let span2 = (0, 360/pow(2, 7.0)*mapView.frame.size.width/256);
        //print(span2)
        return span2
    }

    
}

