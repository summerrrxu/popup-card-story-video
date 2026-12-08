#!/usr/bin/env swift
// Pop-Up Card Story Video Stitcher (macOS Native, Zero External Dependencies)
// Combines multiple AI-generated scene clips (--clip) and/or approved pop-up
// card stills (--still, Channel C Local 3D Flipbook Edition) into a unified
// 16:9 H.264 MP4 with 3D horizontal-hinge page-flip transitions & audio mixing.

import AVFoundation
import CoreImage
import CoreGraphics
import AppKit

enum SourceKind {
    case video
    case still
}

struct ClipSpec {
    let kind: SourceKind
    let path: String
    let trimStartSec: Double
    let trimEndSec: Double // video: 0 = full end; still: durationSec (default 4.0)
}

func printUsage() {
    let usage = """
    Usage:
      swift stitch_popup_book.swift --output <out.mp4> [--clip <file.mp4>[:trimStart[:trimEnd]] | --still <image.jpg>[:durationSec]] ... [options]

    Options:
      --output <path>          Output .mp4 path (required)
      --clip, -c <spec>        Input video clip, optionally ':trimStartSec' or ':trimStartSec:trimEndSec' (repeatable)
      --still, -s <spec>       Input approved pop-up card still image, optionally ':durationSec' (default 4.0s, repeatable; Channel C 3D Flipbook mode)
      --still-zoom <float>     Subtle centered breathing zoom for --still pages, 0.0..0.08 (default: 0.035)
      --transition <mode>      'flip' (default, 3D pop-up page flip) or 'cut' (clean direct splice)
      --flip-frames <int>      Frames per 3D page flip at target fps (default: 22, ~0.92s @ 24fps)
      --hold-end-frames <int>  Extra frames to hold the final frame (default: 18)
      --audio-mode <mode>      'original' (default, frame-synced scene audio + crossfade bridges),
                               'bgm' (use --bgm audio/video file), or 'silent'
      --bgm <path>             External audio/video file when --audio-mode bgm
      --width <int>            Output width (default: 1280)
      --height <int>           Output height (default: 720)
      --fps <int>              Output fps (default: 24)
      --crease-ratio <float>   Horizontal card crease from bottom, 0..1 (default: 0.415)
      --help                   Show this help message
    """
    print(usage)
}

func parsePathAndNumbers(_ raw: String, maxNums: Int) -> (String, [Double]) {
    if FileManager.default.fileExists(atPath: raw) {
        return (raw, [])
    }
    let parts = raw.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
    if maxNums >= 2 && parts.count >= 3 {
        let candidate = parts.dropLast(2).joined(separator: ":")
        if FileManager.default.fileExists(atPath: candidate),
           let n1 = Double(parts[parts.count - 2]),
           let n2 = Double(parts[parts.count - 1]) {
            return (candidate, [n1, n2])
        }
    }
    if maxNums >= 1 && parts.count >= 2 {
        let candidate = parts.dropLast(1).joined(separator: ":")
        if FileManager.default.fileExists(atPath: candidate),
           let n1 = Double(parts[parts.count - 1]) {
            return (candidate, [n1])
        }
    }
    return (raw, [])
}

// Parse CLI arguments
var outputPath = ""
var clipSpecs: [ClipSpec] = []
var stillZoom: Double = 0.035
var transitionMode = "flip"
var flipFrames = 22
var holdEndFrames = 18
var audioMode = "original"
var bgmPath = ""
var outW = 1280
var outH = 720
var fps: Int32 = 24
var creaseRatio: CGFloat = 0.415

let args = Array(CommandLine.arguments.dropFirst())
var argIdx = 0
while argIdx < args.count {
    let arg = args[argIdx]
    func nextVal() -> String {
        argIdx += 1
        guard argIdx < args.count else {
            fputs("Missing value for \(arg)\n", stderr)
            exit(1)
        }
        return args[argIdx]
    }
    switch arg {
    case "--help", "-h":
        printUsage()
        exit(0)
    case "--output", "-o":
        outputPath = nextVal()
    case "--clip", "-c":
        let raw = nextVal()
        let (p, nums) = parsePathAndNumbers(raw, maxNums: 2)
        let tStart = nums.count >= 1 ? max(0.0, nums[0]) : 0.0
        let tEnd   = nums.count >= 2 ? max(0.0, nums[1]) : 0.0
        clipSpecs.append(ClipSpec(kind: .video, path: p, trimStartSec: tStart, trimEndSec: tEnd))
    case "--still", "-s":
        let raw = nextVal()
        let (p, nums) = parsePathAndNumbers(raw, maxNums: 1)
        let dur = nums.count >= 1 ? max(0.5, nums[0]) : 4.0
        clipSpecs.append(ClipSpec(kind: .still, path: p, trimStartSec: 0.0, trimEndSec: dur))
    case "--still-zoom":
        stillZoom = max(0.0, min(0.08, Double(nextVal()) ?? 0.035))
    case "--transition":
        transitionMode = nextVal().lowercased()
    case "--flip-frames":
        flipFrames = max(4, Int(nextVal()) ?? 22)
    case "--hold-end-frames":
        holdEndFrames = max(0, Int(nextVal()) ?? 18)
    case "--audio-mode":
        audioMode = nextVal().lowercased()
    case "--bgm":
        bgmPath = nextVal()
    case "--width":
        outW = max(320, Int(nextVal()) ?? 1280)
    case "--height":
        outH = max(240, Int(nextVal()) ?? 720)
    case "--fps":
        fps = Int32(max(12, Int(nextVal()) ?? 24))
    case "--crease-ratio":
        creaseRatio = CGFloat(Double(nextVal()) ?? 0.415)
    default:
        fputs("Unknown argument: \(arg)\n", stderr)
        printUsage()
        exit(1)
    }
    argIdx += 1
}

if outputPath.isEmpty || clipSpecs.isEmpty {
    fputs("Error: --output and at least one --clip or --still are required.\n", stderr)
    printUsage()
    exit(1)
}
if audioMode == "bgm" && bgmPath.isEmpty {
    fputs("Error: --bgm <path> is required when --audio-mode bgm.\n", stderr)
    exit(1)
}

let ciContext = CIContext(options: [.useSoftwareRenderer: false])
let colorSpace = CGColorSpaceCreateDeviceRGB()

func easeInOutSine(_ t: Double) -> Double {
    return -(cos(.pi * t) - 1.0) / 2.0
}

func loadStillFrames(_ spec: ClipSpec) -> [CGImage] {
    let url = URL(fileURLWithPath: spec.path)
    guard let nsImg = NSImage(contentsOf: url),
          let baseCG = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Failed to load still image: \(spec.path)")
    }
    let W = CGFloat(outW)
    let H = CGFloat(outH)
    let srcW = CGFloat(baseCG.width)
    let srcH = CGFloat(baseCG.height)
    // Aspect-fill cleanly so 16:9 stills fill edge-to-edge without black bars
    let coverScale = max(W / srcW, H / srcH)
    let totalOutFrames = max(1, Int(round(spec.trimEndSec * Double(fps))))
    var frames: [CGImage] = []
    frames.reserveCapacity(totalOutFrames)

    for f in 0..<totalOutFrames {
        let rawT = totalOutFrames > 1 ? Double(f) / Double(totalOutFrames - 1) : 0.0
        let eased = easeInOutSine(rawT)
        let scale = coverScale * CGFloat(1.0 + stillZoom * eased)
        let drawW = srcW * scale
        let drawH = srcH * scale
        let drawX = (W - drawW) / 2.0
        let drawY = (H - drawH) / 2.0
        guard let ctx = CGContext(
            data: nil, width: outW, height: outH, bitsPerComponent: 8, bytesPerRow: outW * 4,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else {
            fatalError("Failed to create CGContext for still frame")
        }
        ctx.interpolationQuality = .high
        ctx.draw(baseCG, in: CGRect(x: drawX, y: drawY, width: drawW, height: drawH))
        guard let cg = ctx.makeImage() else {
            fatalError("Failed to render still frame for \(spec.path)")
        }
        frames.append(cg)
    }
    print("Loaded still \(url.lastPathComponent): \(frames.count) frames @ \(fps)fps (\(String(format: "%.2f", spec.trimEndSec))s, zoom=\(String(format: "%.1f", stillZoom * 100))%)")
    return frames
}

func loadClipFrames(_ spec: ClipSpec) throws -> [CGImage] {
    if spec.kind == .still {
        return loadStillFrames(spec)
    }
    let asset = AVURLAsset(url: URL(fileURLWithPath: spec.path))
    guard let vTrack = asset.tracks(withMediaType: .video).first else {
        fatalError("No video track found in \(spec.path)")
    }
    let durSec = CMTimeGetSeconds(asset.duration)
    let reader = try AVAssetReader(asset: asset)
    let out = AVAssetReaderTrackOutput(track: vTrack, outputSettings: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
    ])
    out.alwaysCopiesSampleData = false
    reader.add(out)
    guard reader.startReading() else {
        fatalError("AVAssetReader failed on \(spec.path): \(String(describing: reader.error))")
    }

    var rawFrames: [(Double, CGImage)] = []
    let endLimit = spec.trimEndSec > 0 ? spec.trimEndSec : durSec + 1.0
    while let sb = out.copyNextSampleBuffer() {
        let t = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sb))
        if t < spec.trimStartSec { continue }
        if t > endLimit { break }
        if let pb = CMSampleBufferGetImageBuffer(sb) {
            var ci = CIImage(cvPixelBuffer: pb)
            let sx = CGFloat(outW) / ci.extent.width
            let sy = CGFloat(outH) / ci.extent.height
            if abs(sx - 1.0) > 0.001 || abs(sy - 1.0) > 0.001 {
                ci = ci.transformed(by: CGAffineTransform(scaleX: sx, y: sy))
            }
            if let cg = ciContext.createCGImage(ci, from: CGRect(x: 0, y: 0, width: outW, height: outH)) {
                rawFrames.append((t - spec.trimStartSec, cg))
            }
        }
    }

    guard let lastT = rawFrames.last?.0 else { return [] }
    let totalOutFrames = max(1, Int(round(lastT * Double(fps))))
    var resampled: [CGImage] = []
    resampled.reserveCapacity(totalOutFrames)
    var idx = 0
    for f in 0..<totalOutFrames {
        let targetT = Double(f) / Double(fps)
        while idx + 1 < rawFrames.count && rawFrames[idx + 1].0 <= targetT {
            idx += 1
        }
        resampled.append(rawFrames[idx].1)
    }
    print("Loaded clip \(URL(fileURLWithPath: spec.path).lastPathComponent): \(resampled.count) frames @ \(fps)fps")
    return resampled
}

func renderPopUpPageFlip(imgA: CGImage, imgB: CGImage, progress rawP: Double) -> CGImage {
    let p = easeInOutSine(max(0.0, min(1.0, rawP)))
    let W = CGFloat(outW)
    let H = CGFloat(outH)
    let yCreaseCI = round(H * creaseRatio)

    let ciA = CIImage(cgImage: imgA)
    let ciB = CIImage(cgImage: imgB)
    let fullRect = CGRect(x: 0, y: 0, width: W, height: H)
    let upperRect = CGRect(x: 0, y: yCreaseCI, width: W, height: H - yCreaseCI)
    let lowerRect = CGRect(x: 0, y: 0, width: W, height: yCreaseCI)

    func shade(_ img: CIImage, brightness: CGFloat) -> CIImage {
        let f = CIFilter(name: "CIColorMatrix")!
        f.setValue(img, forKey: kCIInputImageKey)
        f.setValue(CIVector(x: brightness, y: 0, z: 0, w: 0), forKey: "inputRVector")
        f.setValue(CIVector(x: 0, y: brightness, z: 0, w: 0), forKey: "inputGVector")
        f.setValue(CIVector(x: 0, y: 0, z: brightness, w: 0), forKey: "inputBVector")
        f.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
        return f.outputImage!
    }

    func warpQuad(_ img: CIImage, tl: CGPoint, tr: CGPoint, br: CGPoint, bl: CGPoint) -> CIImage {
        let f = CIFilter(name: "CIPerspectiveTransform")!
        f.setValue(img, forKey: kCIInputImageKey)
        f.setValue(CIVector(cgPoint: tl), forKey: "inputTopLeft")
        f.setValue(CIVector(cgPoint: tr), forKey: "inputTopRight")
        f.setValue(CIVector(cgPoint: br), forKey: "inputBottomRight")
        f.setValue(CIVector(cgPoint: bl), forKey: "inputBottomLeft")
        return f.outputImage!
    }

    var composed: CIImage
    var leadingYCI: CGFloat = yCreaseCI
    var shadowStrength: CGFloat = 0.0
    var isPhase1 = true

    if p < 0.5 {
        isPhase1 = true
        let localT = p * 2.0
        let angle = localT * (.pi / 2.0)
        let cosA = CGFloat(cos(angle))
        let sinA = CGFloat(sin(angle))

        let bgUpper = shade(ciB.cropped(to: upperRect), brightness: 0.72 + 0.28 * CGFloat(localT))
        let bgLower = shade(ciA.cropped(to: lowerRect), brightness: 1.0 - 0.28 * sinA)
        composed = bgUpper.composited(over: bgLower)

        let topH = (H - yCreaseCI) * max(0.012, cosA)
        let yTop = yCreaseCI + topH
        let bulgeX = W * 0.13 * sinA
        let warped = warpQuad(
            shade(ciA.cropped(to: upperRect), brightness: 1.0 - 0.24 * sinA),
            tl: CGPoint(x: -bulgeX, y: yTop),
            tr: CGPoint(x: W + bulgeX, y: yTop),
            br: CGPoint(x: W, y: yCreaseCI),
            bl: CGPoint(x: 0, y: yCreaseCI)
        )
        composed = warped.composited(over: composed)
        leadingYCI = yTop
        shadowStrength = sinA
    } else {
        isPhase1 = false
        let localT = (p - 0.5) * 2.0
        let angle = (1.0 - localT) * (.pi / 2.0)
        let cosA = CGFloat(cos(angle))
        let sinA = CGFloat(sin(angle))

        let bgUpper = ciB.cropped(to: upperRect)
        let bgLower = shade(ciA.cropped(to: lowerRect), brightness: 0.72 + 0.14 * CGFloat(localT))
        composed = bgUpper.composited(over: bgLower)

        let botH = yCreaseCI * max(0.012, cosA)
        let yBot = yCreaseCI - botH
        let bulgeX = W * 0.13 * sinA
        let warped = warpQuad(
            shade(ciB.cropped(to: lowerRect), brightness: 0.84 + 0.16 * CGFloat(localT)),
            tl: CGPoint(x: 0, y: yCreaseCI),
            tr: CGPoint(x: W, y: yCreaseCI),
            br: CGPoint(x: W + bulgeX, y: yBot),
            bl: CGPoint(x: -bulgeX, y: yBot)
        )
        composed = warped.composited(over: composed)
        leadingYCI = yBot
        shadowStrength = sinA
    }

    let baseCG = ciContext.createCGImage(composed.cropped(to: fullRect), from: fullRect)!
    let ctx = CGContext(
        data: nil, width: outW, height: outH, bitsPerComponent: 8, bytesPerRow: outW * 4,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    )!
    ctx.draw(baseCG, in: fullRect)

    let creaseColors = [
        CGColor(red: 0.18, green: 0.14, blue: 0.10, alpha: 0.0),
        CGColor(red: 0.18, green: 0.14, blue: 0.10, alpha: 0.28 * shadowStrength),
        CGColor(red: 0.18, green: 0.14, blue: 0.10, alpha: 0.0)
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: creaseColors, locations: [0.0, 0.5, 1.0]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: yCreaseCI - 22), end: CGPoint(x: 0, y: yCreaseCI + 22), options: [])
    }

    if shadowStrength > 0.03 {
        let shadowH: CGFloat = 34.0 * shadowStrength
        let shadowColors = [
            CGColor(red: 0.15, green: 0.11, blue: 0.08, alpha: 0.34 * shadowStrength),
            CGColor(red: 0.15, green: 0.11, blue: 0.08, alpha: 0.0)
        ] as CFArray
        if let sGrad = CGGradient(colorsSpace: colorSpace, colors: shadowColors, locations: [0.0, 1.0]) {
            if isPhase1 {
                ctx.drawLinearGradient(sGrad, start: CGPoint(x: 0, y: leadingYCI), end: CGPoint(x: 0, y: leadingYCI + shadowH), options: [])
            } else {
                ctx.drawLinearGradient(sGrad, start: CGPoint(x: 0, y: leadingYCI), end: CGPoint(x: 0, y: leadingYCI - shadowH), options: [])
            }
        }
        let rimH = 2.0 + 5.0 * shadowStrength
        ctx.setFillColor(CGColor(red: 0.98, green: 0.96, blue: 0.91, alpha: 0.92 * min(1.0, shadowStrength * 2.2)))
        ctx.fill(CGRect(x: 0, y: leadingYCI - rimH / 2.0, width: W, height: rimH))
    }

    return ctx.makeImage()!
}

func appendFrame(_ cg: CGImage, adaptor: AVAssetWriterInputPixelBufferAdaptor, frameIndex: Int64) {
    while !adaptor.assetWriterInput.isReadyForMoreMediaData {
        usleep(2000)
    }
    guard let pool = adaptor.pixelBufferPool else { fatalError("No pixel buffer pool") }
    var pbOpt: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pbOpt)
    guard let pb = pbOpt else { fatalError("Failed to create CVPixelBuffer") }

    CVPixelBufferLockBaseAddress(pb, [])
    let base = CVPixelBufferGetBaseAddress(pb)!
    let rowBytes = CVPixelBufferGetBytesPerRow(pb)
    let ctx = CGContext(
        data: base, width: outW, height: outH, bitsPerComponent: 8, bytesPerRow: rowBytes,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    )!
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: outW, height: outH))
    CVPixelBufferUnlockBaseAddress(pb, [])

    adaptor.append(pb, withPresentationTime: CMTime(value: frameIndex, timescale: fps))
}

// 1. Decode all video clips & still pages
var allClips: [[CGImage]] = []
for spec in clipSpecs {
    allClips.append(try loadClipFrames(spec))
}

let hasAnyVideoClip = clipSpecs.contains { $0.kind == .video }
let needsAudioMux = (audioMode == "bgm") || (audioMode == "original" && hasAnyVideoClip)
let videoOnlyPath = needsAudioMux ? (outputPath + ".video_only.mp4") : outputPath
let videoOnlyURL = URL(fileURLWithPath: videoOnlyPath)
try? FileManager.default.removeItem(at: videoOnlyURL)

let outDir = videoOnlyURL.deletingLastPathComponent()
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let writer = try AVAssetWriter(outputURL: videoOnlyURL, fileType: .mp4)
let videoSettings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: outW,
    AVVideoHeightKey: outH,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 8_000_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ] as [String: Any]
]
let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
videoInput.expectsMediaDataInRealTime = false
let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: videoInput,
    sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: outW,
        kCVPixelBufferHeightKey as String: outH
    ]
)
writer.add(videoInput)
guard writer.startWriting() else { fatalError("Writer failed: \(String(describing: writer.error))") }
writer.startSession(atSourceTime: .zero)

var sceneTimeline: [(spec: ClipSpec, dstStartSec: Double, durSec: Double)] = []
var outFrameIdx: Int64 = 0
let useFlip = (transitionMode == "flip")

for s in 0..<allClips.count {
    let frames = allClips[s]
    let startSec = Double(outFrameIdx) / Double(fps)
    for cg in frames {
        appendFrame(cg, adaptor: adaptor, frameIndex: outFrameIdx)
        outFrameIdx += 1
    }
    let clipDurSec = Double(frames.count) / Double(fps)
    sceneTimeline.append((clipSpecs[s], startSec, clipDurSec))

    if s + 1 < allClips.count && useFlip {
        let lastA = frames.last!
        let firstB = allClips[s + 1].first!
        for tf in 1...flipFrames {
            let progress = Double(tf) / Double(flipFrames + 1)
            let flipCG = renderPopUpPageFlip(imgA: lastA, imgB: firstB, progress: progress)
            appendFrame(flipCG, adaptor: adaptor, frameIndex: outFrameIdx)
            outFrameIdx += 1
        }
    } else if s + 1 == allClips.count && holdEndFrames > 0, let endFrame = frames.last {
        for _ in 0..<holdEndFrames {
            appendFrame(endFrame, adaptor: adaptor, frameIndex: outFrameIdx)
            outFrameIdx += 1
        }
    }
}

videoInput.markAsFinished()
let vSem = DispatchSemaphore(value: 0)
writer.finishWriting {
    if writer.status != .completed {
        fatalError("Video render failed: \(String(describing: writer.error))")
    }
    vSem.signal()
}
vSem.wait()

let totalVideoSec = Double(outFrameIdx) / Double(fps)
if !needsAudioMux {
    print("SUCCESS (silent): \(outputPath) (\(String(format: "%.2f", totalVideoSec))s, mode=\(transitionMode))")
    exit(0)
}

// 2. Mux audio cleanly onto the rendered video
let vAsset = AVURLAsset(url: videoOnlyURL)
guard let srcV = vAsset.tracks(withMediaType: .video).first else { fatalError("Missing rendered video track") }
let totalDur = srcV.timeRange.duration

let comp = AVMutableComposition()
let compV = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
try compV.insertTimeRange(CMTimeRange(start: .zero, duration: totalDur), of: srcV, at: .zero)

let aEven = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
let aOdd  = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
let pEven = AVMutableAudioMixInputParameters(track: aEven)
let pOdd  = AVMutableAudioMixInputParameters(track: aOdd)

var audioAdded = false

if audioMode == "bgm" {
    let bAsset = AVURLAsset(url: URL(fileURLWithPath: bgmPath))
    if let srcA = bAsset.tracks(withMediaType: .audio).first {
        audioAdded = true
        let refDurSec = CMTimeGetSeconds(srcA.timeRange.duration)
        let crossfade = min(1.4, refDurSec * 0.2)
        let usableChunk = max(1.0, refDurSec - 0.35)
        var cursorSec = 0.0
        var loopIdx = 0
        while cursorSec < totalVideoSec - 0.05 {
            let takeSec = min(usableChunk, totalVideoSec - cursorSec)
            let tr = (loopIdx % 2 == 0) ? aEven : aOdd
            let pr = (loopIdx % 2 == 0) ? pEven : pOdd
            try tr.insertTimeRange(
                CMTimeRange(start: .zero, duration: CMTime(seconds: takeSec, preferredTimescale: 600)),
                of: srcA,
                at: CMTime(seconds: cursorSec, preferredTimescale: 600)
            )
            if loopIdx > 0 {
                pr.setVolumeRamp(fromStartVolume: 0.0, toEndVolume: 1.0, timeRange: CMTimeRange(
                    start: CMTime(seconds: cursorSec, preferredTimescale: 600),
                    duration: CMTime(seconds: min(crossfade, takeSec * 0.4), preferredTimescale: 600)
                ))
            }
            if cursorSec + takeSec < totalVideoSec - 0.05 {
                let fOut = min(crossfade, takeSec * 0.4)
                pr.setVolumeRamp(fromStartVolume: 1.0, toEndVolume: 0.0, timeRange: CMTimeRange(
                    start: CMTime(seconds: cursorSec + takeSec - fOut, preferredTimescale: 600),
                    duration: CMTime(seconds: fOut, preferredTimescale: 600)
                ))
                cursorSec += (takeSec - crossfade)
            } else {
                let endFade = min(1.8, takeSec * 0.4)
                pr.setVolumeRamp(fromStartVolume: 1.0, toEndVolume: 0.0, timeRange: CMTimeRange(
                    start: CMTime(seconds: totalVideoSec - endFade, preferredTimescale: 600),
                    duration: CMTime(seconds: endFade, preferredTimescale: 600)
                ))
                break
            }
            loopIdx += 1
        }
    }
} else {
    // original mode: preserve each video clip's lyric-free instrumental audio frame-synced + gentle bridge tails across page flips
    let flipDurSec = useFlip ? (Double(flipFrames) / Double(fps)) : 0.0
    var segIdx = 0
    for (idx, item) in sceneTimeline.enumerated() {
        if item.spec.kind == .still { continue }
        let asset = AVURLAsset(url: URL(fileURLWithPath: item.spec.path))
        guard let srcA = asset.tracks(withMediaType: .audio).first else { continue }
        audioAdded = true
        let srcDurSec = CMTimeGetSeconds(srcA.timeRange.duration)

        let leadIn = (idx > 0 && useFlip) ? min(item.spec.trimStartSec, flipDurSec) : 0.0
        let srcStart = item.spec.trimStartSec - leadIn
        let dstStart = item.dstStartSec - leadIn
        let playDur  = min(item.durSec + leadIn, min(srcDurSec - srcStart, totalVideoSec - dstStart))
        if playDur <= 0.05 { continue }

        let tr = (segIdx % 2 == 0) ? aEven : aOdd
        let pr = (segIdx % 2 == 0) ? pEven : pOdd
        try tr.insertTimeRange(
            CMTimeRange(start: CMTime(seconds: srcStart, preferredTimescale: 600), duration: CMTime(seconds: playDur, preferredTimescale: 600)),
            of: srcA,
            at: CMTime(seconds: dstStart, preferredTimescale: 600)
        )
        let fIn = min(0.35, playDur * 0.3)
        let fOut = min(0.55, playDur * 0.35)
        pr.setVolumeRamp(fromStartVolume: 0.0, toEndVolume: 1.0, timeRange: CMTimeRange(start: CMTime(seconds: dstStart, preferredTimescale: 600), duration: CMTime(seconds: fIn, preferredTimescale: 600)))
        pr.setVolumeRamp(fromStartVolume: 1.0, toEndVolume: 0.0, timeRange: CMTimeRange(start: CMTime(seconds: dstStart + playDur - fOut, preferredTimescale: 600), duration: CMTime(seconds: fOut, preferredTimescale: 600)))
        segIdx += 1

        let nextHasLeadIn = (idx + 1 < sceneTimeline.count) && (sceneTimeline[idx + 1].spec.kind == .video) && (sceneTimeline[idx + 1].spec.trimStartSec >= flipDurSec * 0.6)
        let gapDur = (idx + 1 < sceneTimeline.count) ? flipDurSec : (Double(holdEndFrames) / Double(fps))
        if gapDur > 0.25 && !nextHasLeadIn {
            let bridgeSrcStart = max(0.0, srcStart + playDur - 1.25)
            let bridgeDstStart = dstStart + playDur - 0.15
            let bridgeDur = min(gapDur + 0.15, min(srcDurSec - bridgeSrcStart, totalVideoSec - bridgeDstStart))
            if bridgeDur > 0.15 {
                let bTr = (segIdx % 2 == 0) ? aEven : aOdd
                let bPr = (segIdx % 2 == 0) ? pEven : pOdd
                try bTr.insertTimeRange(
                    CMTimeRange(start: CMTime(seconds: bridgeSrcStart, preferredTimescale: 600), duration: CMTime(seconds: bridgeDur, preferredTimescale: 600)),
                    of: srcA,
                    at: CMTime(seconds: bridgeDstStart, preferredTimescale: 600)
                )
                let peak: Float = 0.35
                let bFadeIn = min(0.24, bridgeDur * 0.25)
                let bFadeOut = max(0.05, bridgeDur - bFadeIn)
                bPr.setVolumeRamp(fromStartVolume: 0.0, toEndVolume: peak, timeRange: CMTimeRange(start: CMTime(seconds: bridgeDstStart, preferredTimescale: 600), duration: CMTime(seconds: bFadeIn, preferredTimescale: 600)))
                bPr.setVolumeRamp(fromStartVolume: peak, toEndVolume: 0.0, timeRange: CMTimeRange(start: CMTime(seconds: bridgeDstStart + bFadeIn, preferredTimescale: 600), duration: CMTime(seconds: bFadeOut, preferredTimescale: 600)))
                segIdx += 1
            }
        }
    }
}

let finalURL = URL(fileURLWithPath: outputPath)
try? FileManager.default.removeItem(at: finalURL)

if !audioAdded {
    try FileManager.default.moveItem(at: videoOnlyURL, to: finalURL)
    print("SUCCESS (no audio found in sources): \(outputPath) (\(String(format: "%.2f", totalVideoSec))s)")
    exit(0)
}

let mix = AVMutableAudioMix()
mix.inputParameters = [pEven, pOdd]

guard let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Failed to create AVAssetExportSession")
}
exporter.outputURL = finalURL
exporter.outputFileType = .mp4
exporter.audioMix = mix
exporter.shouldOptimizeForNetworkUse = true

let mSem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously {
    if exporter.status == .completed {
        try? FileManager.default.removeItem(at: videoOnlyURL)
        print("SUCCESS: \(outputPath) (\(String(format: "%.2f", totalVideoSec))s, mode=\(transitionMode), audio=\(audioMode))")
    } else {
        fatalError("Final audio mux failed: \(String(describing: exporter.error))")
    }
    mSem.signal()
}
mSem.wait()
