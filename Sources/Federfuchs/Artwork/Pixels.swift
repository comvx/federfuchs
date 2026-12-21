import CoreGraphics
import Foundation

typealias RGB = UInt32
typealias Dot = (Int, Int)

/// Integer coordinates, inclusive bounds. All colors are packed 0xRRGGBB.
final class Pixels {
    var buffer: [RGB]
    let height: Int

    init(height: Int = 111) {
        self.height = height
        buffer = Array(repeating: 0, count: 220 * height)
    }

    var seed: UInt32 = 42
    var coat = FoxCoat.at(0)
    var compactStrike = false

    func image(transparent: Bool = false) -> CGImage {
        let alpha: CGImageAlphaInfo = transparent ? .premultipliedFirst : .noneSkipFirst
        // The desktop sprite reserves zero for transparent pixels.
        let pixels = transparent ? buffer.map { $0 == 0 ? 0 : $0 | 0xff000000 } : buffer

        let data = pixels.withUnsafeBytes { Data($0) }
        let format = CGBitmapInfo.byteOrder32Little.rawValue | alpha.rawValue
        return CGImage(width: 220, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: 220 * 4, space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: format),
                       provider: CGDataProvider(data: data as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }

    func random(_ n: Int) -> Int {
        seed = seed &* 1664525 &+ 1013904223
        return Int(seed >> 8) % n
    }

    func dot(_ x: Int, _ y: Int, _ c: RGB) {
        guard x >= 0, x < 220, y >= 0, y < height else { return }
        buffer[y * 220 + x] = c
    }

    func box(_ x: Int, _ y: Int, _ r: Int, _ b: Int, _ c: RGB) {
        let left = max(0, x), top = max(0, y), right = min(219, r), bottom = min(height-1, b)
        guard left <= right, top <= bottom else { return }
        for j in top...bottom {
            for i in left...right { buffer[j * 220 + i] = c }
        }
    }

    func oval(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ c: RGB) {
        for i in -h...h {
            let t = Double(i) / (Double(h) + 0.4)
            let span = Int((Double(w) + 0.4) * sqrt(1 - t * t))
            box(x - span, y + i, x + span, y + i, c)
        }
    }

    func line(_ points: [Dot], _ c: RGB) {
        for ((x, y), (u, v)) in zip(points, points.dropFirst()) {
            let n = max(1, abs(u - x), abs(v - y))
            for i in 0...n {
                dot(x + (u - x) * i / n, y + (v - y) * i / n, c)
            }
        }
    }

    func shape(_ points: [Dot], _ fill: RGB, _ stroke: RGB? = nil) {
        let ys = points.map(\.1)
        let edges = points + [points[0]]
        var xs: [Int] = []
        for y in ys.min()!...ys.max()! {
            xs.removeAll(keepingCapacity: true)
            for ((a,b),(u,v)) in zip(edges, edges.dropFirst()) where (b > y) != (v > y) {
                xs.append(a + (y - b) * (u - a) / (v - b))
            }
            xs.sort()
            for i in stride(from: 0, to: xs.count, by: 2) {
                box(xs[i], y, xs[i+1], y, fill)
            }
        }
        line(edges, stroke ?? fill)
    }

    func star(_ x: Int, _ y: Int, _ size: Int, _ c: RGB) {
        box(x-size, y, x+size, y, c)
        box(x, y-size-1, x, y+size+1, c)
    }
}
