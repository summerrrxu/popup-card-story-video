#!/usr/bin/env swift
// Pop-Up Card 2.5D Layered Cutout Stop-Motion Renderer (macOS Native, Zero Dependencies)
// Option 2 (Local Code-Generated Video) engine:
// - Extracts crisp white-bordered stickers from #00FF00 chroma-key sheets with green despill
// - Renders 1280x720 24fps H.264 with 10fps stop-motion cadence, 3D spring stand-up,
//   multi-pose character hopping/cheering, ground contact shadows, passing vehicles,
//   popping hearts/stars, OR smooth before->after turning-point dissolves.

import AVFoundation
import CoreGraphics
import CoreImage
import AppKit

func printUsage() {
    let usage = """
    Usage:
      swift render_cutout_scene.swift --stage <empty_stage.jpg> --output <scene.mp4> [options]

    Modes:
      --mode <mode>           'multipose' (default, 3-pose hopping + cheering cutouts),
                              'single' (single-pose hopping cutouts), or
                              'dissolve' (poetic cross-dissolve from --stage to --end-stage)

    Required:
      --stage <path>          Empty 3D pop-up card stage still (or Start still for 'dissolve' mode)
      --output, -o <path>     Output .mp4 path

    Optional Cutout Sheets (for 'multipose' / 'single' modes):
      --poses-sheet <path>    16:9 #00FF00 chroma-key sheet (2 rows: top=Person A, bottom=Person B;
                              left=stand, middle=hop, right=cheer)
      --props-sheet <path>    16:9 #00FF00 chroma-key 2x2 prop sheet (TL=vehicle L, TR=vehicle R,
                              BL=heart, BR=sparkle star)
      --end-stage <path>      End keyframe still (required for --mode dissolve)

    Timing & Output:
      --duration <float>      Clip duration in seconds (default: 6.0)
      --fps <int>             Output fps (default: 24)
      --stop-fps <float>      Stop-motion cutout cadence fps (default: 10.0)
      --audio <path>          Optional background music (.mp3 / .m4a / .mp4)
      --width <int>           Output width (default: 1280)
      --height <int>          Output height (default: 720)
      --help                  Show this help message
    """
    print(usage)
}

var stagePath = ""
var endStagePath = ""
var posesPath = ""
var propsPath = ""
var outputPath = ""
var audioPath = ""
var mode = "multipose"
var durationSec: Double = 6.0
var fps: Int32 = 24
var stopMotionFps: Double = 10.0
var outW = 1280
var outH = 720

let args = Array(CommandLine.arguments.dropFirst())
var i = 0
while i < args.count {
    let arg = args[i]
    func nextVal() -> String {
        i += 1
        guard i < args.count else {
            fputs("Missing value for \(arg)\n", stderr)
            exit(1)
        }
        return args[i]
    }
    switch arg {
    case "--help", "-h":
        printUsage()
        exit(0)
    case "--stage":       stagePath = nextVal()
    case "--end-stage":   endStagePath = nextVal()
    case "--poses-sheet": posesPath = nextVal()
    case "--props-sheet": propsPath = nextVal()
    case "--output", "-o": outputPath = nextVal()
    case "--audio":       audioPath = nextVal()
    case "--mode":        mode = nextVal().lowercased()
    case "--duration":    durationSec = max(1.5, Double(nextVal()) ?? 6.0)
    case "--fps":         fps = Int32(max(12, Int(nextVal()) ?? 24))
    case "--stop-fps":    stopMotionFps = max(4.0, min(24.0, Double(nextVal()) ?? 10.0))
    case "--width":       outW = max(320, Int(nextVal()) ?? 1280)
    case "--height":      outH = max(240, Int(nextVal()) ?? 720)
    default:
        fputs("Unknown argument: \(arg)\n", stderr)
        printUsage()
        exit(1)
    }
    i += 1
}

if stagePath.isEmpty || outputPath.isEmpty {
    fputs("Error: --stage and --output are required.\n", stderr)
    printUsage()
    exit(1)
}
if mode == "dissolve" && endStagePath.isEmpty {
    fputs("Error: --end-stage is required for --mode dissolve.\n", stderr)
    exit(1)
}

let colorSpace = CGColorSpaceCreateDeviceRGB()
let totalFrames = Int(round(durationSec * Double(fps)))

func loadCG(_ path: String) -> CGImage {
    guard let ns = NSImage(contentsOfFile: path),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Failed to load image: \(path)")
    }
    return cg
}

// Chroma-key #00FF00 background while preserving crisp white sticker borders & despilling green fringe
func chromaKeyRegion(_ src: CGImage, normRect: CGRect) -> CGImage? {
    let sw = src.width
    let sh = src.height
    let rx = max(0, Int(floor(normRect.origin.x * CGFloat(sw))))
    let ry = max(0, Int(floor(normRect.origin.y * CGFloat(sh))))
    let rw = min(sw - rx, Int(ceil(normRect.size.width * CGFloat(sw))))
    let rh = min(sh - ry, Int(ceil(normRect.size.height * CGFloat(sh))))
    guard rw > 4, rh > 4,
          let cropped = src.cropping(to: CGRect(x: rx, y: ry, width: rw, height: rh)) else {
        return nil
    }

    var pixels = [UInt8](repeating: 0, count: rw * rh * 4)
    let ctx = CGContext(
        data: &pixels, width: rw, height: rh, bitsPerComponent: 8, bytesPerRow: rw * 4,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.draw(cropped, in: CGRect(x: 0, y: 0, width: rw, height: rh))

    var minX = rw, maxX = 0, minY = rh, maxY = 0
    for y in 0..<rh {
        for x in 0..<rw {
            let idx = (y * rw + x) * 4
            let r = Float(pixels[idx])
            let g = Float(pixels[idx + 1])
            let b = Float(pixels[idx + 2])
            let maxRB = max(r, b)
            let greenExcess = g - maxRB

            let alpha: Float
            if greenExcess > 48.0 && g > 95.0 {
                alpha = 0.0
            } else if greenExcess > 16.0 && g > 75.0 {
                alpha = 1.0 - (greenExcess - 16.0) / 32.0
            } else {
                alpha = 1.0
            }

            if alpha <= 0.02 {
                pixels[idx] = 0; pixels[idx + 1] = 0; pixels[idx + 2] = 0; pixels[idx + 3] = 0
            } else {
                var nr = r, ng = g, nb = b
                if ng > maxRB + 6.0 {
                    ng = maxRB
                    if alpha < 0.95 && maxRB > 140.0 {
                        let lift = min(255.0, maxRB * 1.08)
                        nr = max(nr, lift); ng = max(ng, lift); nb = max(nb, lift)
                    }
                }
                let a = min(1.0, max(0.0, alpha))
                pixels[idx]     = UInt8(min(255.0, max(0.0, nr * a)))
                pixels[idx + 1] = UInt8(min(255.0, max(0.0, ng * a)))
                pixels[idx + 2] = UInt8(min(255.0, max(0.0, nb * a)))
                pixels[idx + 3] = UInt8(min(255.0, max(0.0, a * 255.0)))
                if a > 0.25 {
                    if x < minX { minX = x }; if x > maxX { maxX = x }
                    if y < minY { minY = y }; if y > maxY { maxY = y }
                }
            }
        }
    }

    guard let keyed = ctx.makeImage(), minX < maxX, minY < maxY else { return nil }
    let pad = 3
    let tx = max(0, minX - pad)
    let ty = max(0, minY - pad)
    let tw = min(rw - tx, (maxX - minX + 1) + pad * 2)
    let th = min(rh - ty, (maxY - minY + 1) + pad * 2)
    return keyed.cropping(to: CGRect(x: tx, y: ty, width: tw, height: th)) ?? keyed
}

// Auto-split a horizontal row of stickers on #00FF00 into individual tight sprites left-to-right
func extractRowSprites(_ src: CGImage, yStartNorm: CGFloat, yEndNorm: CGFloat) -> [CGImage] {
    let sw = src.width
    let sh = src.height
    let ry = max(0, Int(floor(yStartNorm * CGFloat(sh))))
    let rh = max(1, min(sh - ry, Int(ceil((yEndNorm - yStartNorm) * CGFloat(sh)))))
    guard let rowCrop = src.cropping(to: CGRect(x: 0, y: ry, width: sw, height: rh)) else { return [] }

    var pixels = [UInt8](repeating: 0, count: sw * rh * 4)
    let ctx = CGContext(
        data: &pixels, width: sw, height: rh, bitsPerComponent: 8, bytesPerRow: sw * 4,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.draw(rowCrop, in: CGRect(x: 0, y: 0, width: sw, height: rh))

    var colHasInk = [Bool](repeating: false, count: sw)
    for x in 0..<sw {
        var hits = 0
        for y in stride(from: 0, to: rh, by: 2) {
            let idx = (y * sw + x) * 4
            let r = Float(pixels[idx]), g = Float(pixels[idx + 1]), b = Float(pixels[idx + 2])
            if !((g - max(r, b)) > 38.0 && g > 90.0) { hits += 1 }
        }
        if hits >= 4 { colHasInk[x] = true }
    }

    var spans: [(Int, Int)] = []
    var inSpan = false
    var sStart = 0
    for x in 0..<sw {
        if colHasInk[x] && !inSpan { inSpan = true; sStart = x }
        else if !colHasInk[x] && inSpan {
            inSpan = false
            if x - sStart >= sw / 16 { spans.append((sStart, x)) }
        }
    }
    if inSpan && sw - sStart >= sw / 16 { spans.append((sStart, sw)) }

    var out: [CGImage] = []
    for (sx, ex) in spans {
        let nx = max(0.0, (CGFloat(sx) - 4.0) / CGFloat(sw))
        let nw = min(1.0 - nx, (CGFloat(ex - sx) + 8.0) / CGFloat(sw))
        if let sp = chromaKeyRegion(src, normRect: CGRect(x: nx, y: yStartNorm, width: nw, height: yEndNorm - yStartNorm)) {
            out.append(sp)
        }
    }
    return out
}

func clamp01(_ x: Double) -> Double { max(0.0, min(1.0, x)) }
func easeOutBack(_ t: Double, overshoot: Double = 1.65) -> Double {
    let x = clamp01(t)
    let c3 = overshoot + 1.0
    return 1.0 + c3 * pow(x - 1.0, 3.0) + overshoot * pow(x - 1.0, 2.0)
}
func easeInOutSine(_ t: Double) -> Double {
    let x = clamp01(t)
    return -(cos(.pi * x) - 1.0) / 2.0
}

func drawGroundShadow(ctx: CGContext, cx: CGFloat, groundY: CGFloat, width: CGFloat, height: CGFloat, alpha: CGFloat) {
    if alpha <= 0.01 || width <= 2 { return }
    ctx.saveGState()
    let colors = [
        CGColor(red: 0.35, green: 0.28, blue: 0.20, alpha: alpha),
        CGColor(red: 0.35, green: 0.28, blue: 0.20, alpha: 0.0)
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
        ctx.translateBy(x: cx, y: groundY)
        ctx.scaleBy(x: 1.0, y: height / max(1.0, width))
        ctx.drawRadialGradient(grad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: width / 2.0, options: [.drawsBeforeStartLocation])
    }
    ctx.restoreGState()
}

func drawStandee(
    ctx: CGContext, img: CGImage, anchorX: CGFloat, anchorY: CGFloat, targetH: CGFloat,
    scaleX: CGFloat = 1.0, scaleY: CGFloat = 1.0, tiltDeg: CGFloat = 0.0,
    alpha: CGFloat = 1.0, jumpHeight: CGFloat = 0.0
) {
    if alpha <= 0.01 || scaleY <= 0.01 { return }
    let aspect = CGFloat(img.width) / max(1.0, CGFloat(img.height))
    let drawW = targetH * aspect
    let shadowScale = max(0.45, 1.0 - jumpHeight / 140.0) * min(1.0, scaleY)
    drawGroundShadow(ctx: ctx, cx: anchorX, groundY: anchorY + 4.0, width: drawW * 0.78 * shadowScale, height: 18.0 * shadowScale, alpha: 0.24 * alpha * shadowScale)

    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.interpolationQuality = .high
    ctx.translateBy(x: anchorX, y: anchorY + jumpHeight)
    ctx.rotate(by: tiltDeg * .pi / 180.0)
    ctx.scaleBy(x: scaleX, y: scaleY)
    ctx.draw(img, in: CGRect(x: -drawW / 2.0, y: 0, width: drawW, height: targetH))
    ctx.restoreGState()
}

func drawFloatingSticker(ctx: CGContext, img: CGImage, cx: CGFloat, cy: CGFloat, targetH: CGFloat, scale: CGFloat, rotDeg: CGFloat, alpha: CGFloat) {
    if alpha <= 0.01 || scale <= 0.01 { return }
    let aspect = CGFloat(img.width) / max(1.0, CGFloat(img.height))
    let drawH = targetH * scale
    let drawW = drawH * aspect
    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.interpolationQuality = .high
    ctx.translateBy(x: cx, y: cy)
    ctx.rotate(by: rotDeg * .pi / 180.0)
    ctx.draw(img, in: CGRect(x: -drawW / 2.0, y: -drawH / 2.0, width: drawW, height: drawH))
    ctx.restoreGState()
}

let stageCG = loadCG(stagePath)
let endStageCG: CGImage? = endStagePath.isEmpty ? nil : loadCG(endStagePath)

var personASprites: [CGImage] = []
var personBSprites: [CGImage] = []
if !posesPath.isEmpty && mode != "dissolve" {
    let posesCG = loadCG(posesPath)
    personASprites = extractRowSprites(posesCG, yStartNorm: 0.0, yEndNorm: 0.50)
    personBSprites = extractRowSprites(posesCG, yStartNorm: 0.50, yEndNorm: 1.0)
    print("Auto-extracted pose sprites: Person A=\(personASprites.count), Person B=\(personBSprites.count)")
}

var propTL: CGImage? = nil
var propTR: CGImage? = nil
var propHeart: CGImage? = nil
var propStar: CGImage? = nil
if !propsPath.isEmpty && mode != "dissolve" {
    let propsCG = loadCG(propsPath)
    propTL    = chromaKeyRegion(propsCG, normRect: CGRect(x: 0.01, y: 0.01, width: 0.49, height: 0.50))
    propTR    = chromaKeyRegion(propsCG, normRect: CGRect(x: 0.50, y: 0.01, width: 0.49, height: 0.50))
    propHeart = chromaKeyRegion(propsCG, normRect: CGRect(x: 0.02, y: 0.51, width: 0.47, height: 0.48))
    propStar  = chromaKeyRegion(propsCG, normRect: CGRect(x: 0.51, y: 0.51, width: 0.47, height: 0.48))
}

func pickPose(_ list: [CGImage], role: Int) -> CGImage? {
    guard !list.isEmpty else { return nil }
    if mode == "single" || list.count == 1 { return list[0] }
    if role == 0 { return list[0] }                     // stand
    if role == 1 { return list[list.count / 2] }        // hop/wave
    return list[list.count - 1]                         // cheer
}

let needsAudio = !audioPath.isEmpty
let videoOnlyPath = needsAudio ? (outputPath + ".video_only.mp4") : outputPath
let videoOnlyURL = URL(fileURLWithPath: videoOnlyPath)
try? FileManager.default.removeItem(at: videoOnlyURL)
try? FileManager.default.createDirectory(at: videoOnlyURL.deletingLastPathComponent(), withIntermediateDirectories: true)

let writer = try AVAssetWriter(outputURL: videoOnlyURL, fileType: .mp4)
let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: outW,
    AVVideoHeightKey: outH,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 8_000_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ] as [String: Any]
])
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

let W = CGFloat(outW)
let H = CGFloat(outH)

for f in 0..<totalFrames {
    let smoothT = Double(f) / Double(fps)
    let t = floor(smoothT * stopMotionFps) / stopMotionFps

    while !adaptor.assetWriterInput.isReadyForMoreMediaData { usleep(2000) }
    guard let pool = adaptor.pixelBufferPool else { fatalError("No pool") }
    var pbOpt: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pbOpt)
    guard let pb = pbOpt else { fatalError("No pb") }

    CVPixelBufferLockBaseAddress(pb, [])
    let ctx = CGContext(
        data: CVPixelBufferGetBaseAddress(pb)!, width: outW, height: outH, bitsPerComponent: 8,
        bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    )!
    ctx.interpolationQuality = .high

    // 1. Background stage with gentle continuous breath (1.0 -> 1.03)
    let camZoom = CGFloat(1.0 + 0.03 * easeInOutSine(smoothT / durationSec))
    func drawCover(_ img: CGImage, alpha: CGFloat) {
        let cover = max(W / CGFloat(img.width), H / CGFloat(img.height)) * camZoom
        let dw = CGFloat(img.width) * cover
        let dh = CGFloat(img.height) * cover
        ctx.saveGState()
        ctx.setAlpha(alpha)
        ctx.draw(img, in: CGRect(x: (W - dw) / 2.0, y: (H - dh) / 2.0, width: dw, height: dh))
        ctx.restoreGState()
    }
    drawCover(stageCG, alpha: 1.0)

    if mode == "dissolve", let endCG = endStageCG {
        let dStart = durationSec * 0.34
        let dSpan  = durationSec * 0.24
        let dissolve = easeInOutSine((smoothT - dStart) / max(0.2, dSpan))
        if dissolve > 0.005 { drawCover(endCG, alpha: CGFloat(dissolve)) }
    } else {
        // 2. Mid-ground props (passing vehicles)
        if let vL = propTL {
            let pop = easeOutBack(t / 0.38, overshoot: 1.35)
            let driveP = easeInOutSine((t - 0.30) / max(1.0, durationSec - 0.9))
            let x = W * (0.78 - 0.54 * CGFloat(driveP))
            let bounce = CGFloat(abs(sin(t * 14.0)) * 3.2)
            drawStandee(ctx: ctx, img: vL, anchorX: x, anchorY: H * 0.355, targetH: H * 0.19, scaleY: CGFloat(max(0.05, pop)), tiltDeg: CGFloat(sin(t * 14.0) * 1.4), alpha: CGFloat(clamp01(t / 0.12)), jumpHeight: bounce)
        }
        if let vR = propTR {
            let pop = easeOutBack((t - 0.08) / 0.38, overshoot: 1.35)
            let driveP = easeInOutSine((t - 0.45) / max(1.0, durationSec - 1.1))
            let x = W * (0.22 + 0.54 * CGFloat(driveP))
            let bounce = CGFloat(abs(sin(t * 16.0 + 1.0)) * 2.8)
            if t >= 0.05 {
                drawStandee(ctx: ctx, img: vR, anchorX: x, anchorY: H * 0.325, targetH: H * 0.145, scaleY: CGFloat(max(0.05, pop)), tiltDeg: CGFloat(sin(t * 16.0 + 1.0) * 1.4), alpha: CGFloat(clamp01((t - 0.05) / 0.12)), jumpHeight: bounce)
            }
        }

        // 3. Foreground Couple (~35% height, polished stand-up right at start -> hop -> center cheer)
        let coupleH = H * 0.355
        let floorY = H * 0.115
        let walkStart = min(0.75, durationSec * 0.14)
        let walkEnd   = durationSec * 0.58
        let walkP = clamp01((t - walkStart) / max(0.5, walkEnd - walkStart))
        let walkEased = easeInOutSine(walkP)

        let aX = W * (0.19 + (0.425 - 0.19) * CGFloat(walkEased))
        let bX = W * (0.81 + (0.575 - 0.81) * CGFloat(walkEased))

        let popA = easeOutBack((t + 0.06) / 0.42, overshoot: 1.45)
        let popB = easeOutBack((t + 0.02) / 0.44, overshoot: 1.45)

        var aJump: CGFloat = 0, bJump: CGFloat = 0
        var aTilt: CGFloat = 0, bTilt: CGFloat = 0
        var aSX: CGFloat = 1, aSY: CGFloat = CGFloat(max(0.20, popA))
        var bSX: CGFloat = 1, bSY: CGFloat = CGFloat(max(0.20, popB))
        var aRole = 0, bRole = 0

        if t >= walkStart && t < walkEnd {
            let hops = 4.0
            let pA = (walkP * hops).truncatingRemainder(dividingBy: 1.0)
            let iA = Int(floor(walkP * hops))
            let arcA = sin(pA * .pi)
            aJump = CGFloat(arcA * 38.0)
            aTilt = CGFloat((iA % 2 == 0 ? 1.0 : -1.0) * 6.0 * arcA)
            aSY = CGFloat(0.95 + 0.08 * arcA); aSX = CGFloat(1.04 - 0.06 * arcA)
            aRole = (arcA > 0.30) ? 1 : 0

            let pB = (walkP * hops + 0.16).truncatingRemainder(dividingBy: 1.0)
            let iB = Int(floor(walkP * hops + 0.16))
            let arcB = sin(pB * .pi)
            bJump = CGFloat(arcB * 36.0)
            bTilt = CGFloat((iB % 2 == 0 ? -1.0 : 1.0) * 6.0 * arcB)
            bSY = CGFloat(0.95 + 0.08 * arcB); bSX = CGFloat(1.04 - 0.06 * arcB)
            bRole = (arcB > 0.30) ? 1 : 0
        } else if t >= walkEnd {
            let ct = t - walkEnd
            let bounce = max(0.0, sin((ct * 1.4).truncatingRemainder(dividingBy: 1.0) * .pi * 1.35))
            aJump = CGFloat(bounce * 28.0); bJump = CGFloat(bounce * 28.0)
            aTilt = CGFloat(-4.0 * bounce); bTilt = CGFloat(4.0 * bounce)
            aSY = CGFloat(0.97 + 0.06 * bounce); bSY = CGFloat(0.97 + 0.06 * bounce)
            let flipPose = Int(floor(ct * 2.2)) % 2 == 0
            aRole = flipPose ? 2 : 1
            bRole = flipPose ? 2 : 1
        }

        if let spA = pickPose(personASprites, role: aRole) {
            drawStandee(ctx: ctx, img: spA, anchorX: aX, anchorY: floorY, targetH: coupleH, scaleX: aSX, scaleY: aSY, tiltDeg: aTilt, jumpHeight: aJump)
        }
        if let spB = pickPose(personBSprites, role: bRole) {
            drawStandee(ctx: ctx, img: spB, anchorX: bX, anchorY: floorY, targetH: coupleH, scaleX: bSX, scaleY: bSY, tiltDeg: bTilt, jumpHeight: bJump)
        }

        // 4. Popping Heart & Sparkle Stars on reunion
        let heartStart = walkEnd + 0.08
        if t >= heartStart {
            let ht = t - heartStart
            if let heart = propHeart {
                let s = easeOutBack(ht / 0.42, overshoot: 2.0)
                drawFloatingSticker(ctx: ctx, img: heart, cx: W * 0.50, cy: H * 0.515 + CGFloat(sin(ht * 4.5) * 7.0 + min(16.0, ht * 9.0)), targetH: H * 0.11, scale: CGFloat(max(0.01, s)), rotDeg: CGFloat(sin(ht * 3.8) * 5.5), alpha: CGFloat(clamp01(ht / 0.15)))
            }
            if let star = propStar, ht >= 0.16 {
                let s1 = easeOutBack((ht - 0.16) / 0.38, overshoot: 1.8) * (0.88 + 0.14 * sin(ht * 7.0))
                drawFloatingSticker(ctx: ctx, img: star, cx: W * 0.355, cy: H * 0.53 + CGFloat(sin(ht * 5.0) * 6.0), targetH: H * 0.065, scale: CGFloat(max(0.01, s1)), rotDeg: CGFloat(ht * 24.0), alpha: CGFloat(clamp01((ht - 0.16) / 0.14)))
                let s2 = easeOutBack((ht - 0.24) / 0.38, overshoot: 1.8) * (0.88 + 0.14 * cos(ht * 7.0))
                if ht >= 0.24 {
                    drawFloatingSticker(ctx: ctx, img: star, cx: W * 0.645, cy: H * 0.53 + CGFloat(cos(ht * 5.0) * 6.0), targetH: H * 0.065, scale: CGFloat(max(0.01, s2)), rotDeg: CGFloat(-ht * 24.0), alpha: CGFloat(clamp01((ht - 0.24) / 0.14)))
                }
            }
        }
    }

    CVPixelBufferUnlockBaseAddress(pb, [])
    adaptor.append(pb, withPresentationTime: CMTime(value: Int64(f), timescale: fps))
}

videoInput.markAsFinished()
let vSem = DispatchSemaphore(value: 0)
writer.finishWriting {
    if writer.status != .completed { fatalError("Render failed: \(String(describing: writer.error))") }
    vSem.signal()
}
vSem.wait()

if !needsAudio {
    print("SUCCESS (silent): \(outputPath) (\(String(format: "%.2f", durationSec))s, mode=\(mode))")
    exit(0)
}

// Mux optional audio with soft fade-out
let vAsset = AVURLAsset(url: videoOnlyURL)
let aAsset = AVURLAsset(url: URL(fileURLWithPath: audioPath))
let comp = AVMutableComposition()
if let srcV = vAsset.tracks(withMediaType: .video).first,
   let compV = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) {
    try compV.insertTimeRange(CMTimeRange(start: .zero, duration: srcV.timeRange.duration), of: srcV, at: .zero)
}
var audioMix: AVMutableAudioMix? = nil
if let srcA = aAsset.tracks(withMediaType: .audio).first,
   let compA = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) {
    let takeDur = CMTime(seconds: min(durationSec, CMTimeGetSeconds(srcA.timeRange.duration)), preferredTimescale: 600)
    try compA.insertTimeRange(CMTimeRange(start: .zero, duration: takeDur), of: srcA, at: .zero)
    let p = AVMutableAudioMixInputParameters(track: compA)
    let fOut = min(0.7, durationSec * 0.2)
    p.setVolumeRamp(fromStartVolume: 1.0, toEndVolume: 0.0, timeRange: CMTimeRange(start: CMTime(seconds: durationSec - fOut, preferredTimescale: 600), duration: CMTime(seconds: fOut, preferredTimescale: 600)))
    let mix = AVMutableAudioMix()
    mix.inputParameters = [p]
    audioMix = mix
}

let finalURL = URL(fileURLWithPath: outputPath)
try? FileManager.default.removeItem(at: finalURL)
guard let exporter = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetHighestQuality) else { fatalError("Exporter failed") }
exporter.outputURL = finalURL
exporter.outputFileType = .mp4
exporter.audioMix = audioMix
exporter.shouldOptimizeForNetworkUse = true

let mSem = DispatchSemaphore(value: 0)
exporter.exportAsynchronously {
    if exporter.status == .completed {
        try? FileManager.default.removeItem(at: videoOnlyURL)
        print("SUCCESS: \(outputPath) (\(String(format: "%.2f", durationSec))s, mode=\(mode))")
    } else {
        fatalError("Audio mux failed: \(String(describing: exporter.error))")
    }
    mSem.signal()
}
mSem.wait()
