//
//  FluxMeterApp.swift
//  FluxMeter
//
//  Created by fmakino on 2026/03/04.
//

import SwiftUI

@main
struct FluxMeterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 200, minHeight: 140)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 240, height: 160)
        .windowLevel(.floating)
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
