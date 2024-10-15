//
//  WeatherlyWiseApp.swift
//  Weather
//
//  Created by Steven Spencer on 8/19/24.
//

import SwiftUI
import BackgroundTasks
import WidgetKit
import CoreLocation

@main
struct WeatherlyWiseApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject var notificationManager = NotificationManager()
    @AppStorage("gps_location", store: UserDefaults(suiteName: "group.DBJQ6YJG82.com.rightdevllc.weather")) var gps_location: String = ""


    @StateObject var wvm = WeatherViewModel()
    @State var bgTime: Int = 0
    @State var activeTime: Int = 0
    @State var locationString: String = ""
    @State var locPermission: Bool = UserDefaults.standard.bool(forKey: "locationSetting")
    @StateObject var day = DayClass()
    @StateObject var userDefaults = UserDefaultsManager()
    @StateObject var viewModel = WeatherViewModel()
    init() {
        registerBackgroundTasks()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
            
            .onChange(of: scenePhase) {oldPhase, newPhase in
                if newPhase == .background {
                    let secondsStamp = Int(Date().timeIntervalSince1970)
                    UserDefaults.standard.set(secondsStamp, forKey: "backgrounded")
                    scheduleAppRefresh()
                    //print("background ")
                    bgTime = Int(Date().timeIntervalSince1970)
                    print("App in background")
                    if UserDefaults.standard.bool(forKey: "whenInUse") {
                        LocationManager().manager.requestAlwaysAuthorization()
                    }
                    LocationManager().manager.stopUpdatingLocation()
                    LocationManager().manager.startMonitoringSignificantLocationChanges()
                } else if newPhase == .active {
                    print("App Active")
                    WidgetCenter.shared.reloadAllTimelines()
                    activeTime = Int(Date().timeIntervalSince1970)
                    //print(activeTime)
                    print(activeTime - bgTime)
                    let timeInBackground: Int = activeTime - bgTime
                    if (timeInBackground > (5 * 60  * 1)) {
                        wvm.fetchWeather(caller: "scenePhase", filter: 5, location: userDefaults.selectedLocation, completion: { x in
                            print("fetched data ")
                        })
                    }
                    LocationManager().manager.startUpdatingLocation()
                    LocationManager.shared.stopMonitoringSignificantLocationChanges()
                } else {
                    LocationManager().manager.stopUpdatingLocation()
                    LocationManager().manager.startMonitoringSignificantLocationChanges()
                }
                
            }
        }
    }
        
    private func saveCoordinate2(_ coordinate: CLLocationCoordinate2D) {
            let defaults = UserDefaults.standard
            let coordinateDict: [String: Double] = ["latitude": coordinate.latitude, "longitude": coordinate.longitude]
            defaults.set(coordinateDict, forKey: "savedCoordinate")
        }
    
    private func getCoordinate(of address: String, completion: @escaping (CLLocationCoordinate2D?, Error?) -> Void) {
        let geocoder = CLGeocoder()

        geocoder.geocodeAddressString(address) { (placemarks, error) in
            if let error = error {
                completion(nil, error)  // Return error if something goes wrong
                return
            }
            
            if let placemark = placemarks?.first,
               let location = placemark.location {
                let coordinate = location.coordinate
                completion(coordinate, nil)  // Return the coordinates as CLLocationCoordinate2D
            } else {
                // Handle case where no placemarks are found
                completion(nil, NSError(domain: "GeocodingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "No coordinates found"]))
            }
        }
    }
    
    private func getCoordinateString(of address: String, completion: @escaping (String, Error?) -> Void) {
        let geocoder = CLGeocoder()
        
        geocoder.geocodeAddressString(address) { (placemarks, error) in
            if let error = error {
                completion("", error)  // Return error if something goes wrong
                return
            }
            
            if let placemark = placemarks?.first,
               let location = placemark.location {
                let latitude = String(format: "%.5f", location.coordinate.latitude)
                let longitude = String(format: "%.5f", location.coordinate.longitude)
                let coordinateString = "\(latitude), \(longitude)"
                completion(coordinateString, nil)  // Return the coordinates as a String
            } else {
                // Handle case where no placemarks are found
                completion("", NSError(domain: "GeocodingError", code: 1, userInfo: [NSLocalizedDescriptionKey: "No coordinates found"]))
            }
        }
    }

    private func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.rightdevllc.weather.refresh", using: nil) { task in
            print("BGAppRefreshTask started with identifier: \(task.identifier)")
            handleAppRefresh(task: task as! BGAppRefreshTask)
        }
    }

    private func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: "com.rightdevllc.weather.refresh")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes from now

        do {
            try BGTaskScheduler.shared.submit(request)
            print("Successfully scheduled BGAppRefreshTask with identifier: \(request.identifier)")
        } catch {
            print("Could not schedule app refresh: \(error.localizedDescription)")
        }
    }

    private func handleAppRefresh(task: BGAppRefreshTask) {
        print("Handling BGAppRefreshTask...")
        
        // Reschedule the next refresh task
        scheduleAppRefresh()
        print("Scheduled the next BGAppRefreshTask.")

        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1

        let operation = BlockOperation {
            print("Performing the background refresh operation.")

            WeatherViewModel().fetchWeather(caller: "handleAppRefresh", filter: 5, location: UserDefaultsManager().selectedLocation, completion: { data in
                print("Background refresh operation completed.")
            })
        }

        task.expirationHandler = {
            print("BGAppRefreshTask is expiring. Cancelling operations...")
            queue.cancelAllOperations()
        }

        operation.completionBlock = {
            if operation.isCancelled {
                print("BGAppRefreshTask was cancelled.")
            } else {
                print("BGAppRefreshTask completed successfully.")
            }
            task.setTaskCompleted(success: !operation.isCancelled)
        }

        queue.addOperation(operation)
        print("Operation added to the queue.")
    }

