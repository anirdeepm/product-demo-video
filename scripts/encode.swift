// encode <list.txt> <out.mp4> <fps> <width> <height> [audio.wav]
// Each line of list.txt is an image path; one line = one output frame (repeat a path to hold it).
// H.264 High, BT.709; optional audio muxed as AAC.
import AVFoundation
import CoreImage
import Foundation
import ImageIO

let a = CommandLine.arguments
guard a.count >= 6, let fps = Int32(a[3]), let W = Int(a[4]), let H = Int(a[5]) else {
  print("usage: encode list.txt out.mp4 fps width height [audio.wav]"); exit(2)
}
let list = try! String(contentsOfFile: a[1], encoding: .utf8).split(separator: "\n").map(String.init).filter { !$0.isEmpty }
let outURL = URL(fileURLWithPath: a[2])
try? FileManager.default.removeItem(at: outURL)
let audioPath: String? = a.count > 6 ? a[6] : nil

let writer = try! AVAssetWriter(outputURL: outURL, fileType: .mp4)
let vset: [String: Any] = [
  AVVideoCodecKey: AVVideoCodecType.h264,
  AVVideoWidthKey: W, AVVideoHeightKey: H,
  AVVideoColorPropertiesKey: [
    AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
    AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
    AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
  ],
  AVVideoCompressionPropertiesKey: [
    AVVideoAverageBitRateKey: W * H * 9,
    AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
    AVVideoMaxKeyFrameIntervalKey: Int(fps) * 2,
    AVVideoAllowFrameReorderingKey: true,
  ],
]
let vin = AVAssetWriterInput(mediaType: .video, outputSettings: vset)
vin.expectsMediaDataInRealTime = false
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: vin, sourcePixelBufferAttributes: [
  kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
  kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H,
])
writer.add(vin)

var ain: AVAssetWriterInput? = nil
var areader: AVAssetReader? = nil
var aout: AVAssetReaderTrackOutput? = nil
if let ap = audioPath {
  let asset = AVURLAsset(url: URL(fileURLWithPath: ap))
  let sem = DispatchSemaphore(value: 0)
  var track: AVAssetTrack? = nil
  Task { track = try? await asset.loadTracks(withMediaType: .audio).first; sem.signal() }
  sem.wait()
  if let t = track {
    areader = try! AVAssetReader(asset: asset)
    aout = AVAssetReaderTrackOutput(track: t, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM])
    areader!.add(aout!)
    let i = AVAssetWriterInput(mediaType: .audio, outputSettings: [
      AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 48000, AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 192000,
    ])
    i.expectsMediaDataInRealTime = false
    writer.add(i); ain = i
  }
}

writer.startWriting()
writer.startSession(atSourceTime: .zero)
areader?.startReading()

let ctx = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])
let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
var cache: (String, CGImage)? = nil
func load(_ p: String) -> CGImage {
  if let c = cache, c.0 == p { return c.1 }
  let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil)!
  let img = CGImageSourceCreateImageAtIndex(src, 0, nil)!
  cache = (p, img); return img
}

var audioDone = ain == nil
let videoEnd = CMTime(value: CMTimeValue(list.count), timescale: fps)
func feedAudio(until limit: CMTime) {
  guard let i = ain, let o = aout, !audioDone else { return }
  while i.isReadyForMoreMediaData {
    guard let s = o.copyNextSampleBuffer() else { i.markAsFinished(); audioDone = true; return }
    let pts = CMSampleBufferGetPresentationTimeStamp(s)
    if pts >= videoEnd { i.markAsFinished(); audioDone = true; return }
    i.append(s)
    if pts > limit { return }
  }
}
for (i, path) in list.enumerated() {
  let now = CMTime(value: CMTimeValue(i), timescale: fps)
  while !vin.isReadyForMoreMediaData {
    feedAudio(until: CMTimeAdd(now, CMTime(value: 1, timescale: 2)))
    Thread.sleep(forTimeInterval: 0.002)
  }
  feedAudio(until: CMTimeAdd(now, CMTime(value: 1, timescale: 2)))
  var pb: CVPixelBuffer? = nil
  CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pb)
  let buf = pb!
  CVPixelBufferLockBaseAddress(buf, [])
  let g = CGContext(data: CVPixelBufferGetBaseAddress(buf), width: W, height: H, bitsPerComponent: 8,
                    bytesPerRow: CVPixelBufferGetBytesPerRow(buf), space: rgb,
                    bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
  g.interpolationQuality = .high
  g.draw(load(path), in: CGRect(x: 0, y: 0, width: W, height: H))
  CVPixelBufferUnlockBaseAddress(buf, [])
  adaptor.append(buf, withPresentationTime: CMTime(value: CMTimeValue(i), timescale: fps))
}
vin.markAsFinished()

while !audioDone {
  feedAudio(until: CMTime.positiveInfinity)
  if !audioDone { Thread.sleep(forTimeInterval: 0.002) }
}

let done = DispatchSemaphore(value: 0)
writer.finishWriting { done.signal() }
done.wait()
if writer.status != .completed { print("failed:", writer.error ?? "unknown"); exit(1) }
print("wrote \(list.count) frames @\(fps) → \(a[2])")
