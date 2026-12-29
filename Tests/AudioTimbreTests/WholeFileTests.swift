//
//  WholeFileTests.swift
//  AudioTimbreTests
//
//  Created by David Sherlock on 2026.
//

import AVFoundation
import XCTest
@testable import AudioTimbre

final class WholeFileTests: XCTestCase {

    /// One read can stop up to 673 frames short of the end of a 32-bit float mono file.
    func testAFloatMonoFileIsReadToItsEnd() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).wav"), count = 33_600
        defer { try? FileManager.default.removeItem(at: url) }
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1))
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count)))
        buffer.frameLength = buffer.frameCapacity
        for index in 0..<count { buffer.floatChannelData?[0][index] = Float(index % 100) / 100 }
        do { try AVAudioFile(forWriting: url, settings: format.settings).write(from: buffer) }
        XCTAssertEqual(try AudioDecoder.decode(fileAt: url).channels.map(\.count), [count])
    }
}
