import Foundation
import zlib

// FFART002 is a sequence of independently compressed clips. A clip contains a
// frame table followed by solid spans. Each span occupies two little-endian
// words: a pixel offset and count (16 bits each), then the opaque BGRA value.
// Transparent pixels have no span. Identical frames share a table entry.
private struct ArtArchive {
    var bytes = Data("FFART002".utf8)
    var clips = 0

    mutating func clip(_ name: String, _ count: Int, relativeTo base: [RGB]? = nil,
                       draw: (Int) -> [RGB]) {
        var words = [UInt32](repeating: 0, count: 1+count*2)
        words[0] = UInt32(count)
        var known: [[UInt32]: Int] = [:]
        for frame in 0..<count {
            let pixels = draw(frame)
            precondition(pixels.count <= Int(UInt16.max))
            var spans = [UInt32]()
            var i = 0
            while i < pixels.count {
                let color = pixels[i]
                if color == 0 || color == base?[i] {
                    i += 1
                    continue
                }
                let start = i
                repeat { i += 1 } while i < pixels.count && pixels[i] == color
                spans.append(UInt32(start) | (UInt32(i-start) << 16))
                spans.append(0xff000000 | color)
            }
            let offset: Int
            if let prior = known[spans] {
                offset = prior
            } else {
                offset = words.count
                known[spans] = offset
                words += spans
            }
            words[1+frame*2] = UInt32(offset)
            words[2+frame*2] = UInt32(offset+spans.count)
        }
        // Group like bytes for zlib. Most spans touch the previous span,
        // fit within 255 pixels and refer to a small local palette.
        let header = 1+count*2
        let runs = (words.count-header)/2
        var palette = [UInt32]()
        var indices = [UInt32:UInt16]()
        var planes = [UInt8](repeating:0,count:runs*6)
        var previous: UInt16 = 0
        for n in 0..<runs {
            let run = words[header+2*n], color = words[header+2*n+1]
            let start = UInt16(truncatingIfNeeded:run)
            let length = UInt16(run >> 16)
            let gap = start &- previous
            previous = start &+ length
            let index: UInt16
            if let existing = indices[color] {
                index = existing
            } else {
                index = UInt16(palette.count)
                indices[color] = index
                palette.append(color)
            }
            planes[n] = UInt8(truncatingIfNeeded:gap)
            planes[n+runs] = UInt8(gap >> 8)
            planes[n+runs*2] = UInt8(truncatingIfNeeded:length)
            planes[n+runs*3] = UInt8(length >> 8)
            planes[n+runs*4] = UInt8(truncatingIfNeeded:index)
            planes[n+runs*5] = UInt8(index >> 8)
        }
        var table = Array(words.prefix(header))
        table.append(UInt32(palette.count))
        table += palette
        var packed = table.withUnsafeBytes { Data($0) }
        packed.append(contentsOf:planes)
        let size = packed.count
        var capacity = compressBound(UInt(size))
        var compressed = [UInt8](repeating: 0, count: Int(capacity))
        let result = packed.withUnsafeBytes { source in
            compress2(&compressed,&capacity,source.bindMemory(to:Bytef.self).baseAddress,UInt(size),6)
        }
        precondition(result == Z_OK && name.utf8.count < 128)
        bytes.append(UInt8(name.utf8.count))
        bytes.append(contentsOf: name.utf8)
        for number in [size,Int(capacity)] {
            withUnsafeBytes(of: UInt32(number).littleEndian) { bytes.append(contentsOf:$0) }
        }
        bytes.append(contentsOf: compressed.prefix(Int(capacity)))
        clips += 1
    }
}

@main
private enum ExportArt {
    static func main() throws {
        precondition(UInt32(1).littleEndian == 1)
        var pack = ArtArchive()
        for place in 0..<20 {
            let background = Pixels()
            background.room(place)
            precondition(!background.buffer.contains(0))
            pack.clip("room.\(place)",1) { _ in background.buffer }
            pack.clip("light.\(place)",40,relativeTo:background.buffer) { frame in
                let layer = Pixels()
                layer.buffer = background.buffer
                layer.ambient(place,frame)
                return layer.buffer
            }
        }
        for machine in 0..<4 {
            pack.clip("keys.\(machine)",machine == 2 ? 120 : 24) { frame in
                let layer = Pixels()
                layer.typewriter(frame,machine:machine)
                return layer.buffer
            }
        }
        let strike = DesktopFox.strikeCount
        for fur in 0..<6 {
            func canvas() -> Pixels {
                let p = Pixels()
                p.coat = FoxCoat.at(fur)
                return p
            }
            for (name,count) in [("paws",8),("grip",strike),("miniGrip",strike)] {
                pack.clip("\(name).\(fur)",count) { frame in
                    let layer = canvas()
                    layer.compactStrike = name == "miniGrip"
                    layer.paws(name == "paws",frame,reminding:name != "paws")
                    return layer.buffer
                }
            }
            for outfit in 0..<8 {
                let id = "\(outfit).\(fur)"
                for (name,count) in [("idle",32),("sleep",36),("type",168),("whip",strike),("miniWhip",strike)] {
                    pack.clip("\(name).\(id)",count) { frame in
                        let layer = canvas()
                        if name == "whip" || name == "miniWhip" {
                            layer.compactStrike = name == "miniWhip"
                            layer.reminderFox(outfit,frame)
                        } else {
                            layer.fox(outfit,name == "sleep",name == "type",frame)
                        }
                        return layer.buffer
                    }
                }
                @MainActor func desktop(_ name: String, _ count: Int, armed: Bool,
                             pose: @MainActor (Int) -> DesktopPose) {
                    pack.clip("pet.\(name).\(id)",count) { frame in
                        let cg = DesktopFox.image(outfit:outfit,pose:pose(frame),carryingWhip:armed,fur:fur)
                        precondition(cg.width == 220 && cg.height == 150 && cg.bytesPerRow == 880)
                        let data = cg.dataProvider!.data!
                        return (data as Data).withUnsafeBytes { Array($0.bindMemory(to:UInt32.self)) }
                    }
                }
                desktop("idle",1,armed:true) { _ in .idle }
                desktop("jump",1,armed:true) { _ in .jump }
                desktop("land",1,armed:true) { _ in .land }
                desktop("strike",strike,armed:true) { .strike($0) }
                desktop("rest",1,armed:false) { _ in .idle }
                desktop("blink",1,armed:false) { _ in .blink }
                desktop("nap",1,armed:false) { _ in .nap }
                desktop("walk",DesktopFox.runCount,armed:false) { .run($0) }
                desktop("write",DesktopFox.writeCount,armed:false) { .write($0) }
            }
        }
        try pack.bytes.write(to:URL(fileURLWithPath:CommandLine.arguments[1]),options:.atomic)
        print("Exported \(pack.clips) clips, \(pack.bytes.count) bytes")
    }
}
