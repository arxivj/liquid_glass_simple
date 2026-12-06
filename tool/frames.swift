// Writes the frames of a video as PNG files, at a steady rate.
//   swift frames.swift <video> <folder> <frames per second>
import AVFoundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
let asset = AVURLAsset(url: URL(fileURLWithPath: args[1]))
let folder = URL(fileURLWithPath: args[2])
let rate = Double(args[3])!
try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

let generator = AVAssetImageGenerator(asset: asset)
generator.requestedTimeToleranceBefore = .zero
generator.requestedTimeToleranceAfter = .zero
generator.appliesPreferredTrackTransform = true

let seconds = CMTimeGetSeconds(asset.duration)
let count = Int(seconds * rate)
for index in 0..<count {
  let time = CMTime(seconds: Double(index) / rate, preferredTimescale: 600)
  guard let image = try? generator.copyCGImage(at: time, actualTime: nil) else { continue }
  let url = folder.appendingPathComponent(String(format: "%04d.png", index))
  let out = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(out, image, nil)
  CGImageDestinationFinalize(out)
}
print("frames", count, "seconds", seconds)
