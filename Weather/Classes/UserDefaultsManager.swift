import Foundation
import SwiftUI
import CoreLocation

class UserDefaultsManager: ObservableObject {
    @Published var color: Int = UserDefaults.standard.integer(forKey: "radarColor")
    @Published var savedLocations: [String] = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? []
    @Published var selectedLocation: String = UserDefaults.standard.string(forKey: "selectedLocation") ?? ""
    @Published var radarSheet: Bool = UserDefaults.standard.bool(forKey: "radarSheet")
    @Published var clLocation: CLLocationCoordinate2D?
    @Published var useCurrent: Bool = UserDefaults.standard.bool(forKey: "useCurrent")
    @Published var locationSetting: Bool = UserDefaults.standard.bool(forKey: "locationSetting")
    @Published var locFromWidget: String = (UserDefaults.standard.string(forKey: "locFromWidget") ?? "independence, ia")

    private var observation: NSKeyValueObservation?  // Remove if not needed

    init() {
        // Add observer for UserDefaults changes
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(radarColorChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(savedLocationsChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(selectedLocationChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(radarSheetChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(CLLocationChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(locPermissionChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(locFromWidgetChanged),
                                               name: UserDefaults.didChangeNotification,
                                               object: nil)
    }
    
    @objc private func CLLocationChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.clLocation = self.getSavedCoordinate()
        }
    }
    
    @objc private func locPermissionChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.locationSetting = UserDefaults.standard.bool(forKey: "locationSetting")
        }
    }
    
    @objc private func radarSheetChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.radarSheet = UserDefaults.standard.bool(forKey: "radarSheet")
        }
    }
    
    @objc private func radarColorChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.color = UserDefaults.standard.integer(forKey: "radarColor")
        }
    }
    
    @objc private func selectedLocationChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.selectedLocation = UserDefaults.standard.string(forKey: "selectedLocation") ?? ""
        }
    }
    
    @objc private func locFromWidgetChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.locFromWidget = UserDefaults.standard.string(forKey: "locFromWidget") ?? "independence, ia"
        }
    }
    
    @objc private func savedLocationsChanged(notification: Notification) {
        DispatchQueue.main.async {
            self.savedLocations = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? []
        }
    }
    
    func getSavedCoordinate() -> CLLocationCoordinate2D? {
        let defaults = UserDefaults.standard
        if let coordinateDict = defaults.dictionary(forKey: "savedCoordinate") as? [String: Double],
           let latitude = coordinateDict["latitude"],
           let longitude = coordinateDict["longitude"] {
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
        return nil
    }
  
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
