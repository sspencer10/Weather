import SwiftUI

class Logger: ObservableObject {
    @Published var output: String = ""

    static let shared = Logger()

    private init() {
        NotificationCenter.default.addObserver(self, selector: #selector(logMessage(_:)), name: .newLogMessage, object: nil)
    }

    @objc private func logMessage(_ notification: Notification) {
        if let message = notification.object as? String {
            DispatchQueue.main.async {
                self.output.append("\(message)\n")
            }
        }
    }

    func log(_ message: String) {
        NotificationCenter.default.post(name: .newLogMessage, object: message)
    }
}

extension Notification.Name {
    static let newLogMessage = Notification.Name("newLogMessage")
}

struct ConsoleLogView: View {
    @ObservedObject var logger = Logger.shared

    var body: some View {
        ScrollView {
            Text(logger.output)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 30)
        .padding()
        .background(Color.black)
        .foregroundColor(Color.green)
        .onAppear {
            // Any print statement will now be captured by the logger
            print("This will be logged to the view")
        }
    }
}
/*
func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    let output = items.map { "\($0)" }.joined(separator: separator)
    Logger.shared.log(output)
}
*/
