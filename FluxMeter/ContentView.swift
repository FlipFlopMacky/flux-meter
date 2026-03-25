//
//  ContentView.swift
//  FluxMeter
//
//  Created by fmakino on 2026/03/04.
//

import SwiftUI

struct ContentView: View {
    @State private var networkMonitor = NetworkMonitor()

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(WindowConfigurator())
            .background(Color.clear)
    }

    private var content: some View {
        VStack(spacing: 12) {
            Text("FluxMeter")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(spacing: 24) {
                // ダウンロード（受信）
                VStack(spacing: 4) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.blue)
                    Text("受信")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(NetworkMonitor.formatBytes(networkMonitor.bytesReceived))
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    Text(NetworkMonitor.formatSpeed(networkMonitor.bytesPerSecondReceived))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }

                // アップロード（送信）
                VStack(spacing: 4) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.green)
                    Text("送信")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(NetworkMonitor.formatBytes(networkMonitor.bytesSent))
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    Text(NetworkMonitor.formatSpeed(networkMonitor.bytesPerSecondSent))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }

//            Text("システム起動後の累計（ループバック除く）")
//                .font(.system(size: 9))
//                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .padding()
}
