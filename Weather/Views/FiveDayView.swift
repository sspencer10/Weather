import SwiftUI

struct FiveDayView: View {
    
    @StateObject private var wvm = WeatherViewModel()
    @State var isDay: Int = 1
    @State var dayNight: String?
    @State var days: [ForecastDay] = []
    @State var selectedDay: Day?
    @State var show: Bool = false
    @State var location: String
    
    init(location: String) {
        self.location = location
    }
    
    var body: some View {
            if show {
                HStack {
                    ForEach(days) { day in
                        FiveDayRowView(forecastday: day)
                    }
                    .padding(.leading, 5)
                    .padding(.trailing, 5)
                    .padding(.top, 7)
                    .padding(.bottom, 7)
                }
            } else {
                ProgressView()
                    .onAppear {
                        wvm.getDaily(filter: 24, location: location, completion: {x in
                            days = x
                            show = true
                        })
                    }
            }
        
    }
}

struct FiveDayRowView: View {
    
    @Environment(\.scenePhase) var scenePhase
    @StateObject var wvm = WeatherViewModel()
    @State var isHidden = true
    @State var dayNight: String?
    @State var isDay: Int = 1
    let forecastday: ForecastDay
    
    var body: some View {
        VStack {
            Text(forecastday.date.toDayOfWeek())
                .font(.system(size: 14))
            Image("day/\(wvm.imageName(forCode: forecastday.day.condition.code) ?? "")")
                .resizable()
                .frame(width: 29, height: 29)

            Text("\(forecastday.day.mintemp_f, specifier: "%.0f")°/\(forecastday.day.maxtemp_f, specifier: "%.0f")°")
                .font(.system(size: 13))
        }
    }
}




