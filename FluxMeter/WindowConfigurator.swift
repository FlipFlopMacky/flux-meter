//
//  WindowConfigurator.swift
//  FluxMeter
//
//  Created by fmakino on 2026/03/04.
//

import SwiftUI
import AppKit

/// ウィンドウを透過させ、タイトルバーのボタンを隠す
struct WindowConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = ConfiguratorView()
        view.onWindowReady = { window in
            window.isOpaque = false
            window.backgroundColor = .clear
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.standardWindowButton(.closeButton)?.isHidden = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.isMovableByWindowBackground = true
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private class ConfiguratorView: NSView {
        var onWindowReady: ((NSWindow) -> Void)?
        private var hasConfigured = false

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard !hasConfigured, let window = window else { return }
            hasConfigured = true
            DispatchQueue.main.async {
                self.onWindowReady?(window)
            }
        }
    }
}
