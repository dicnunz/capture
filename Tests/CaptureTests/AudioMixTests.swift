import AVFoundation
import Testing
@testable import Capture

@Test func mixingRetainsBothInputsAndOriginalVideo() async throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).mp4")
    defer { try? FileManager.default.removeItem(at: file) }
    try await makeRecording(at: file)

    let original = AVURLAsset(url: file)
    let inputs = try await original.loadTracks(withMediaType: .audio)
    try #require(inputs.count == 2)
    let video = try await samples(of: .video, in: original)
    try #require(!video.isEmpty)

    try await AudioMixTransfer.mixTracks(at: file)

    let mixed = AVURLAsset(url: file)
    let outputs = try await mixed.loadTracks(withMediaType: .audio)
    try #require(outputs.count == 1)
    let formats = try await outputs[0].load(.formatDescriptions)
    let format = try #require(formats.first?.audioStreamBasicDescription)
    #expect(format.mFormatID == kAudioFormatMPEG4AAC)
    #expect(format.mSampleRate == 48_000)
    #expect(format.mChannelsPerFrame == 2)
    let picture = try await samples(of: .video, in: mixed)
    #expect(picture == video)
    let sound = try await samples(of: .audio, in: mixed)
    let pcm = sound.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    // Each input is active for half a second. Sample the middle of each to avoid AAC priming.
    let half = Int(format.mSampleRate) * Int(format.mChannelsPerFrame) / 2
    for offset in [0, half] {
        let start = offset + half / 4
        let end = offset + 3 * half / 4
        try #require(pcm.count >= end)
        #expect(pcm[start..<end].contains { $0.magnitude > 64 })
    }
}

private func makeRecording(at url: URL) async throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
    let demo = AVURLAsset(url: root.appendingPathComponent("docs/demo.mp4"))
    let videoTracks = try await demo.loadTracks(withMediaType: .video)
    let audioTracks = try await demo.loadTracks(withMediaType: .audio)
    let picture = try #require(videoTracks.first)
    let tone = try #require(audioTracks.first)
    let composition = AVMutableComposition()
    let video = try #require(composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid))
    try video.insertTimeRange(CMTimeRange(start: .zero, duration: CMTime(value: 1, timescale: 1)), of: picture, at: .zero)
    let half = CMTime(value: 1, timescale: 2)
    let beep = CMTimeRange(start: CMTime(value: 16, timescale: 1), duration: half)
    for start in [CMTime.zero, half] {
        let audio = try #require(composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid))
        try audio.insertTimeRange(beep, of: tone, at: start)
    }
    let session = try #require(AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetPassthrough))
    try await session.export(to: url, as: .mp4)
}

private func samples(of type: AVMediaType, in asset: AVAsset) async throws -> Data {
    let tracks = try await asset.loadTracks(withMediaType: type)
    let track = try #require(tracks.first)
    let reader = try AVAssetReader(asset: asset)
    let pcm: [String: Any] = [
        AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsFloatKey: false, AVLinearPCMIsNonInterleaved: false
    ]
    let output = AVAssetReaderTrackOutput(track: track, outputSettings: type == .audio ? pcm : nil)
    reader.add(output)
    try #require(reader.startReading())
    var result = Data()
    while let sample = output.copyNextSampleBuffer() {
        guard sample.numSamples > 0 else { continue }
        let data = try #require(sample.dataBuffer)
        var bytes = Data(count: data.dataLength)
        try bytes.withUnsafeMutableBytes { try data.copyDataBytes(to: $0) }
        result.append(bytes)
    }
    try #require(reader.status == .completed)
    return result
}
