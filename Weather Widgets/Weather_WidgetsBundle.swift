//
//  Weather_WidgetsBundle.swift
//  Weather Widgets
//
//  Created by Steven Spencer on 8/18/24.
//

import WidgetKit
import SwiftUI

@main
struct Weather_WidgetsBundle: WidgetBundle {
    var body: some Widget {
        Medium_Widget_Select()
        Medium_Widget()
        Small_Widget_Select()
        Small_Widget()
        LockScreen_Widget_Select()
        LockScreen_Widget()
    }
}

