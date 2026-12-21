/// Only the fox consumes these values. Room, book and hat colors do not change.
struct FoxCoat {
    let main, shade, light, white, cream, cheek, paw, pawLight: RGB
    var classic = false
    var dark = false

    private static let swatches = [
        FoxCoat(main:0xf97930, shade:0xb74429, light:0xffad42, white:0xfff5d2, cream:0xffd692,
                cheek:0xff9a76, paw:0x733333, pawLight:0xbe6242, classic:true),
        FoxCoat(main:0xf1f6ff, shade:0x92adce, light:0xffffff, white:0xffffff, cream:0xc7e1f5,
                cheek:0xfaa199, paw:0x526381, pawLight:0x96abc5),
        FoxCoat(main:0x5a6074, shade:0x343145, light:0x939db7, white:0xfffae9, cream:0xd4d8e5,
                cheek:0xe48e83, paw:0x46344b, pawLight:0x8a8196, dark:true),
        FoxCoat(main:0x995734, shade:0x63302b, light:0xce8346, white:0xffedc4, cream:0xe8b273,
                cheek:0xed906f, paw:0x5d3130, pawLight:0xa46a4d),
        FoxCoat(main:0xfb7fac, shade:0xb23d70, light:0xffc6c9, white:0xfff5e9, cream:0xffd2cb,
                cheek:0xf45a79, paw:0x853953, pawLight:0xcf6787),
        FoxCoat(main:0x5098ed, shade:0x2b4d9c, light:0x8cd6ff, white:0xf5fdff, cream:0xc3dff7,
                cheek:0xf69b9f, paw:0x314780, pawLight:0x6589c0)
    ]

    static func at(_ index: Int) -> FoxCoat {
        swatches[swatches.indices.contains(index) ? index : 0]
    }
}

extension Pixels {
    func hat(_ outfit: Int, _ dy: Int) {
        let ink: RGB = 0x321f30, gold: RGB = 0xffbd36, gleam: RGB = 0xfff6ac
        func panel(_ path: [Dot], _ paint: RGB, _ stroke: RGB? = nil) {
            shape(path.map { ($0.0,$0.1+dy) },paint,stroke)
        }
        func seam(_ path: [Dot], _ paint: RGB) {
            line(path.map { ($0.0,$0.1+dy) },paint)
        }
        switch outfit {
        case 4:
            // A ruby in the central setting, smaller emeralds and gilt finials.
            panel([(71,14),(82,21),(91,7),(100,21),(111,14),(107,34),
                   (92,36),(75,34)],0xb86522,ink)
            panel([(73,16),(82,23),(91,9),(100,23),(109,16),(106,29),
                   (91,31),(76,29)],gold)
            panel([(75,18),(80,23),(78,27)],gleam)
            panel([(91,11),(84,23),(89,20)],gleam)
            panel([(97,23),(92,21),(93,15)],0xd27927)
            seam([(76,28),(91,30),(106,28)],ink)
            seam([(76,31),(91,33),(106,31)],gleam)
            seam([(77,32),(91,34),(105,32)],gold)
            for (x,y) in [(71,14),(91,7),(111,14)] {
                oval(x,y+dy,3,3,ink)
                oval(x,y+dy,2,2,gold)
                box(x-1,y+dy-1,x,y+dy,gleam)
            }
            panel([(91,17),(96,23),(91,30),(86,23)],0x9b163f,ink)
            panel([(91,19),(94,23),(91,26),(88,23)],0xff3b45)
            box(89,21+dy,90,22+dy,0xffd2ce)
            for x in [80,102] {
                oval(x,25+dy,3,3,ink)
                oval(x,25+dy,2,2,0x139776)
                dot(x-1,24+dy,0x95ffbd)
            }
        case 5:
            // Layered woven brim, coral grosgrain and a daisy.
            panel([(69,31),(71,19),(77,13),(87,10),(100,11),(108,16),
                   (113,29),(130,32),(132,36),(125,39),(105,38),(86,37),
                   (67,40),(54,39),(50,36),(54,33)],0xb06a34,ink)
            panel([(71,28),(74,18),(80,14),(89,12),(100,13),(106,17),(110,28)],0xf8bb54)
            seam([(76,18),(87,14),(99,15),(103,17)],gleam)
            for y in [19,22] {
                for x in stride(from: 76+y%2, through:104, by:5) {
                    box(x,y+dy,x+2,y+dy,0xd48c36)
                }
            }
            panel([(70,24),(86,26),(111,24),(113,30),(87,33),(69,29)],0xe44b3b,ink)
            seam([(72,26),(87,28),(109,26)],0xff8870)
            panel([(52,35),(71,30),(90,32),(112,30),(129,34),(124,37),
                   (94,35),(69,38),(55,37)],0xffd26a)
            seam([(54,35),(75,32),(91,34),(112,32),(127,35)],gleam)
            for x in stride(from:60,through:122,by:5) { dot(x,35+dy,0xbb7436) }
            for (x,y) in [(70,23),(66,27),(69,31),(74,30),(75,25)] {
                oval(x,y+dy,3,3,0xfffae5)
            }
            oval(71,27+dy,3,3,0xcf6c27)
            oval(71,26+dy,2,2,0xffbb2c)
        case 6:
            // Admiral's tricorn with sewn gold trim, neck ties and skull patch.
            panel([(64,29),(51,38),(58,38),(53,47),(68,37),(110,36),(113,29)],0xbd2c3f,ink)
            panel([(53,18),(72,21),(83,11),(89,8),(96,8),(111,21),(129,17),
                   (127,26),(116,35),(89,32),(64,35),(55,27)],0x201d32,ink)
            panel([(58,22),(72,25),(87,12),(93,11),(111,24),(123,22),
                   (116,29),(105,30),(87,26),(66,31)],0x3d3a53)
            seam([(55,20),(72,23),(86,11),(94,10),(111,23),(127,19)],gold)
            seam([(59,27),(66,33),(87,30),(115,33),(122,28)],0xd1954a)
            for i in [-1,0] {
                seam([(83,22+i),(99,30+i)],0xfff1c9)
                seam([(99,22+i),(83,30+i)],0xfff1c9)
            }
            oval(91,20+dy,6,5,0xfff1c9)
            box(88,24+dy,94,27+dy,0xfff1c9)
            for x in [88,94] { oval(x,20+dy,1,2,ink) }
            box(90,23+dy,92,23+dy,ink)
            for x in [90,92] { dot(x,27+dy,ink) }
        case 7:
            // Silk top hat with violet sheen and a red satin band.
            panel([(71,9),(73,6),(82,4),(104,4),(110,7),(106,30),(118,30),
                   (119,34),(111,37),(84,39),(65,36),(63,32),(75,30)],0x1b1928,ink)
            oval(91,8+dy,18,3,0x524866)
            oval(91,8+dy,16,2,0x312b43)
            panel([(75,11),(82,12),(83,29),(77,28)],0x49435c)
            seam([(77,13),(78,24)],0x817894)
            seam([(105,13),(104,24)],0x544868)
            panel([(75,24),(91,26),(107,23),(106,30),(90,33),(76,31)],0xac2449)
            seam([(77,26),(91,28),(104,25)],0xf34c5b)
            box(98,24+dy,104,30+dy,gold)
            box(100,26+dy,102,28+dy,ink)
            seam([(65,33),(75,32),(89,34),(106,31),(117,32)],0x70617d)
            seam([(69,35),(86,37),(108,35)],0x3a344e)
        default:
            break
        }
    }
}
