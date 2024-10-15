/*
 // Save array
 let array = ["Apple", "Banana", "Cherry"]
 UserDefaults.standard.set(array, forKey: "myArrayKey")
 
 // Retrieving the Array
 if let savedArray = UserDefaults.standard.array(forKey: "myArrayKey") as? [String] {
     print(savedArray)
 }
 
 // Retrieve the existing array or create a new one if it doesn't exist
 var array = UserDefaults.standard.array(forKey: "myArrayKey") as? [String] ?? []

 // Add a new element to the array
 array.append("New Element")

 // Save the updated array back to UserDefaults
 UserDefaults.standard.set(array, forKey: "myArrayKey")
 
 */
import Foundation
import SwiftUI
import CoreLocation

import CoreLocation

struct LocationInfo: Identifiable {
    let id = UUID()
    let coordinateString: String
    var town: String
}



struct SavedLocations: View {
    @StateObject private var viewModel = LocationViewModel()
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.dismiss) var dismiss
    @State private var savedLocations = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? ["Tampa, FL"]
    @State private var selectedLocation: String?
    @State private var shouldNavigate = false
    @State var navigateToMainView: Bool = false
    @State var newLocation: String = ""
    @State var city: String = ""
    @State var coordinateStrings = ["27.9517, -82.4588", "42.17, -91.91"]
    @ObservedObject var viewModel2 = AddressSearchViewModel()
    @ObservedObject var viewModel3 = GeocodingViewModel()
    @FocusState private var isSearchFieldFocused: Bool // Manage focus state of the search field
    @State private var isSearchDisabled = false // Disable search updates when suggestion is tapped
    @StateObject var userDefaults = UserDefaultsManager()
    @AppStorage("gps_location", store: UserDefaults(suiteName: "group.DBJQ6YJG82.com.rightdevllc.weather")) var gps_location: String = ""


    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                // Search Bar and Address Results List
                    ZStack(alignment: .leading) {
                        // Background for the TextField
                        Color.white
                            .cornerRadius(5)
                            .shadow(radius: 2)
                        
                        // Show the placeholder text only when the text is empty
                        if viewModel2.searchQuery.isEmpty {
                            Text("Search for a place or address...")
                                .foregroundColor(.gray)
                                .padding(.leading, 10)
                        }
                        
                        // The actual TextField with padding
                        TextField("", text: $viewModel2.searchQuery)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8) // Adjust vertical padding to control height
                            .foregroundColor(.black)
                            .background(Color.clear)
                            .cornerRadius(5)
                            .focused($isSearchFieldFocused) // Bind the search field focus to @FocusState
                            .onChange(of: viewModel2.searchQuery) {
                                // Only update search results if search is not disabled
                                if !isSearchDisabled {
                                    viewModel2.updateSearchResults()
                                }
                            }
                    }
                    if !viewModel2.searchQuery.isEmpty {
                        Button(action: {
                            print(viewModel2.clearText())
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                                .padding(.trailing, 10)
                        }
                    }
                    
                }
                .frame(height: 40) // Set a fixed height for a more compact look
                .padding(.horizontal)
                HStack {
                    Image(systemName: "location.circle.fill")
                        .foregroundColor(.blue)
                        .bold()
                    Text("Use Current Location")
                        .foregroundColor(.blue)
                        .bold()
                    Spacer()
                }
                .padding(.horizontal)
                .onTapGesture {
                    UserDefaults.standard.set(gps_location, forKey: "selectedLocation")
                    dismiss()
                }
                HStack {
                    Button(action: {
                        viewModel3.getCoordinates(for: viewModel2.searchQuery, completion: { x in
                            var array = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? []
                            let newLocation = getCoordinateString(from: x)
                            array.append(newLocation)
                            saveCoordinate(x)
                            UserDefaults.standard.set(array, forKey: "savedLocations")
                            UserDefaults.standard.set(newLocation, forKey: "selectedLocation")
                            dismiss()
                        })
                    }) {
                        Text("Save")
                            .bold()
                            .padding(.horizontal)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .padding()
                }
                .padding()
                
                // Show the list only if there are search results
                if !viewModel2.searchResults.isEmpty {
                    List(viewModel2.searchResults, id: \.self) { result in
                        VStack(alignment: .leading) {
                            Text(result.title)
                                .font(.headline)
                            Text(result.subtitle)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 5)
                        .onTapGesture {
                            // Fill in the text field with the selected address, dismiss the keyboard, and clear the results
                            viewModel2.searchQuery = "\(result.title), \(result.subtitle)"
                            newLocation = viewModel2.searchQuery
                            isSearchFieldFocused = false // Dismiss the keyboard
                            isSearchDisabled = true // Disable further search updates
                            viewModel2.searchResults = [] // Clear the search results to hide the list
                        }
                    }
                    .listStyle(PlainListStyle()) // Native style
                    .frame(height: 150) // Limit the height of the list
                }
                VStack {
                    Text(" ")
                    HStack {
                        Text("Saved Locations")
                            .font(.system(size: 26))
                            .bold()
                            .padding(.horizontal)
                        Spacer()
                        Spacer()
                    }
                    List {
                        ForEach(viewModel.locations) { location in
                            Button(action: {
                                selectedLocation = location.coordinateString
                                print("Selected Location: \(selectedLocation ?? "None")")
                                UserDefaults.standard.set(location.coordinateString, forKey: "selectedLocation")
                                saveCoordinate(convertStringToCoordinate(location.coordinateString) ?? CLLocationCoordinate2D(latitude: 42.167, longitude: -92.015))
                                dismiss()
                            }) {
                                Text(location.town)
                            }
                        }
                        .onDelete(perform: viewModel.deleteLocation)
                    }
                }
                //.navigationTitle("Saved Locations")
                .toolbar {
                    EditButton() // Enables swipe-to-delete functionality
                }
                .onAppear {
                    viewModel.loadSavedLocations()
                }
            }
            .padding(.horizontal)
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
}

   struct SavedLocations_Preview: PreviewProvider {
       static var previews: some View {
           SavedLocations()
       }
   }

class LocationViewModel: ObservableObject {
    @Published var locations: [LocationInfo] = []
    
    func loadSavedLocations() {
        // Load the coordinate strings from UserDefaults
        let coordinateStrings = UserDefaults.standard.array(forKey: "savedLocations") as? [String] ?? []
        getClosestTowns(from: coordinateStrings)
    }
    
    func getClosestTowns(from coordinateStrings: [String]) {
        // Create placeholder LocationInfo objects for each coordinate string
        locations = coordinateStrings.map { LocationInfo(coordinateString: $0, town: "Loading...") }
        
        for (index, coordinateString) in coordinateStrings.enumerated() {
            let components = coordinateString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            
            // Ensure that we have exactly 2 components (latitude and longitude)
            guard components.count == 2,
                  let latitude = Double(components[0]),
                  let longitude = Double(components[1]) else {
                updateTown(at: index, with: "Invalid coordinates")
                continue
            }
            
            // Create a CLLocation from the parsed latitude and longitude
            let location = CLLocation(latitude: latitude, longitude: longitude)
            let geocoder = CLGeocoder() // Create a new instance for each request
            
            // Perform reverse geocoding to find the closest town
            geocoder.reverseGeocodeLocation(location) { [weak self] (placemarks, error) in
                if let error = error {
                    self?.updateTown(at: index, with: "Error: \(error.localizedDescription)")
                    return
                }
                
                // Extract the locality (town/city) from the placemark
                if let placemark = placemarks?.first {
                    if let town = placemark.locality {
                        self?.updateTown(at: index, with: town)
                    } else if let name = placemark.name {
                        self?.updateTown(at: index, with: name)
                    } else {
                        self?.updateTown(at: index, with: "Unknown location")
                    }
                } else {
                    self?.updateTown(at: index, with: "No town found")
                }
            }
        }
    }
    
    
    func deleteLocation(at offsets: IndexSet) {
        // Remove the location from the array
        locations.remove(atOffsets: offsets)
        
        // Update UserDefaults with the new list of coordinate strings
        let updatedCoordinateStrings = locations.map { $0.coordinateString }
        UserDefaults.standard.set(updatedCoordinateStrings, forKey: "savedLocations")
    }
    
    private func updateTown(at index: Int, with town: String) {
        DispatchQueue.main.async {
            if index < self.locations.count {
                self.locations[index].town = town
            }
        }
    }
}

class GeocodingViewModel: ObservableObject {
    @Published var coordinates: CLLocationCoordinate2D? = nil
    @Published var errorMessage: String? = nil
    
    let geocoder = CLGeocoder()
    
    func getCoordinates(for address: String, completion: @escaping (CLLocationCoordinate2D) -> Void) {
        geocoder.geocodeAddressString(address) { (placemarks, error) in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Geocoding failed: \(error.localizedDescription)"
                    self.coordinates = nil
                }
                return
            }
            
            if let placemark = placemarks?.first, let location = placemark.location {
                DispatchQueue.main.async {
                    print("coordinates = \(location.coordinate)")
                    self.coordinates = location.coordinate
                    completion(self.coordinates ?? CLLocationCoordinate2D(latitude: 42.1673839, longitude: -92.0156213))
                    self.errorMessage = nil
                }
            } else {
                DispatchQueue.main.async {
                    self.errorMessage = "No coordinates found."
                    self.coordinates = nil
                    print("coordinates = nil")
                    completion(self.coordinates ?? CLLocationCoordinate2D(latitude: 42.1673839, longitude: -92.0156213))

                }
            }
        }
    }
}
