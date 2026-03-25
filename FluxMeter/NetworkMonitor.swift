//
//  NetworkMonitor.swift
//  FluxMeter
//
//  Created by fmakino on 2026/03/04.
//

import Foundation
import Combine

#if os(macOS)
import Darwin
#endif

/// C関数: sysctl で 64ビットのネットワーク統計を取得（4GB オーバーフロー回避）
@_silgen_name("get_network_stats_64")
func get_network_stats_64(_ bytesIn: UnsafeMutablePointer<UInt64>, _ bytesOut: UnsafeMutablePointer<UInt64>)

/// ネットワークインターフェースの累計通信量を監視
@Observable
final class NetworkMonitor {
    var bytesReceived: UInt64 = 0
    var bytesSent: UInt64 = 0
    var bytesPerSecondReceived: Double = 0
    var bytesPerSecondSent: Double = 0
    var lastUpdate: Date = .distantPast

    private var timer: Timer?
    private let updateInterval: TimeInterval = 1.0
    private var previousBytesReceived: UInt64 = 0
    private var previousBytesSent: UInt64 = 0
    private var hasPreviousSample = false

    init() {
        startMonitoring()
    }

    deinit {
        stopMonitoring()
    }

    func startMonitoring() {
        updateStatistics()
        timer = Timer.scheduledTimer(withTimeInterval: updateInterval, repeats: true) { [weak self] _ in
            self?.updateStatistics()
        }
        RunLoop.current.add(timer!, forMode: .common)
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func updateStatistics() {
        var totalIn: UInt64 = 0
        var totalOut: UInt64 = 0
        get_network_stats_64(&totalIn, &totalOut)

        // 瞬間速度を計算（前回サンプルとの差分 ÷ 経過時間）
        let now = Date()
        if hasPreviousSample {
            let elapsed = now.timeIntervalSince(lastUpdate)
            if elapsed > 0 {
                let deltaIn = totalIn >= previousBytesReceived ? totalIn - previousBytesReceived : 0
                let deltaOut = totalOut >= previousBytesSent ? totalOut - previousBytesSent : 0
                bytesPerSecondReceived = Double(deltaIn) / elapsed
                bytesPerSecondSent = Double(deltaOut) / elapsed
            }
        }
        previousBytesReceived = totalIn
        previousBytesSent = totalOut
        hasPreviousSample = true
        bytesReceived = totalIn
        bytesSent = totalOut
        lastUpdate = now
    }

    /// バイト数を人間が読める形式に変換（B, KB, MB, GB, TB）
    static func formatBytes(_ bytes: UInt64) -> String {
        let units = ["B", "KB", "MB", "GB", "TB"]
        var value = Double(bytes)
        var unitIndex = 0
        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }
        if unitIndex == 0 {
            return "\(Int(value)) \(units[unitIndex])"
        }
        return String(format: "%.2f ", value) + units[unitIndex]
    }

    /// 速度を人間が読める形式に変換（B/s, KB/s, MB/s など）
    static func formatSpeed(_ bytesPerSecond: Double) -> String {
        guard bytesPerSecond > 0 else { return "0 B/s" }
        let units = ["B/s", "KB/s", "MB/s", "GB/s"]
        var value = bytesPerSecond
        var unitIndex = 0
        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }
        if unitIndex == 0 {
            return "\(Int(value)) " + units[unitIndex]
        }
        return String(format: "%.2f ", value) + units[unitIndex]
    }
}
