//
//  SelectLocationIntent.swift
//  Weatherly
//
//  Created by Steven Spencer on 10/13/24.
//

import Foundation
import AppIntents

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct SelectLocationIntent: AppIntent, WidgetConfigurationIntent, CustomIntentMigratedAppIntent, PredictableIntent {
    static let intentClassName = "SelectLocationIntentIntent"

    static var title: LocalizedStringResource = "Select Location Intent"
    static var description = IntentDescription("")

    @Parameter(title: "Select Location", optionsProvider: StringOptionsProvider())
    var Location: String?

    struct StringOptionsProvider: DynamicOptionsProvider {
        func results() async throws -> [String] {
            // TODO: Return possible options here.
            return []
        }
    }

    static var parameterSummary: some ParameterSummary {
        Summary {
            \.$Location
        }
    }

    static var predictionConfiguration: some IntentPredictionConfiguration {
        IntentPrediction(parameters: (\.$Location)) { Location in
            DisplayRepresentation(
                title: "",
                subtitle: ""
            )
        }
    }

    func perform() async throws -> some IntentResult {
        // TODO: Place your refactored intent handler code here.
        return .result()
    }
}

@available(iOS 16.0, macOS 13.0, watchOS 9.0, tvOS 16.0, *)
fileprivate extension IntentDialog {
    static func LocationParameterDisambiguationIntro(count: Int, Location: String) -> Self {
        "There are \(count) options matching ‘\(Location)’."
    }
    static func LocationParameterConfirmation(Location: String) -> Self {
        "Just to confirm, you wanted ‘\(Location)’?"
    }
}

