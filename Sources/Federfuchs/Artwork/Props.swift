/// Both wrists and the machine sample the same eight-frame typing cycle.
/// Frame zero doubles as the resting pose, with neither key depressed.
struct KeyStroke {
    let frame: Int
    private static let height = [0, -1, -3, -2, 0, 1, 0, 0]
    var left: Int { Self.height[frame%8] }
    var right: Int { Self.height[(frame+4)%8] }

    func depth(_ column: Int, _ row: Int) -> Int {
        guard row == 0 else { return 0 }
        return (column == 1 && left == 1) || (column == 6 && right == 1) ? 1 : 0
    }
}

extension Pixels {
    func desk() {
        let ink: RGB = 0x49242e, shadow: RGB = 0x833936
        box(0,80,219,110,ink)
        box(0,81,219,105,0xcf7141)
        for y in [82,89,98,105] {
            box(0,y,219,y,0xad5036)
            box(0,y+1,219,y+1,0xe48a4d)
        }
        for _ in 0..<66 {
            let x = random(220), y = 82+random(23)
            box(x,y,x+random(18),y,random(2)==1 ? 0xf29954 : 0xb85938)
        }
        box(0,107,219,110,shadow)
        oval(99,92,76,8,shadow)
        oval(80,89,60,7,ink)
        // Jade banker's lamp.
        oval(172,89,15,3,shadow)
        oval(172,87,12,3,ink)
        oval(172,86,9,2,0xde9741)
        box(169,50,175,85,ink)
        box(170,52,174,84,0xa35a2f)
        box(171,52,172,84,0xffca65)
        for y in [63,80] {
            oval(172,y,4,2,ink)
            oval(172,y-1,3,1,0xe49442)
        }
        box(183,54,183,67,ink)
        oval(183,68,1,2,0xffd975)
        oval(172,55,7,5,0xffea8a)
        oval(172,55,5,4,0xfffdd7)
        oval(172,37,2,3,ink)
        shape([(155,55),(160,42),(166,38),(178,38),(184,42),(189,55)],0x27625c,ink)
        shape([(157,53),(162,42),(168,39),(176,39),(178,53)],0x378a6b)
        shape([(161,51),(164,43),(168,41),(166,51)],0x72b669)
        box(154,53,190,56,ink)
        box(155,54,189,55,0xffc15f)
        box(159,55,185,55,0xfff6b0)
        // Tea with a small heart.
        oval(187,95,12,2,shadow)
        oval(199,85,5,5,ink)
        oval(199,85,4,4,0xffc576)
        oval(199,85,2,2,shadow)
        shape([(179,78),(196,78),(195,91),(192,94),(183,94),(180,91)],0xffe19f,ink)
        box(181,81,183,90,0xfff6c9)
        box(194,81,194,90,0xde8a55)
        oval(187,78,8,2,0xffe9aa)
        oval(187,78,6,1,0x76302d)
        shape([(185,85),(186,84),(187,85),(189,84),(190,85),(187,89)],0xc04b38)
        // Fern and stacked books.
        oval(15,91,21,4,shadow)
        for _ in 0..<18 {
            let x = random(38)-5, y = 47+random(22)
            let c: [RGB] = [0x376550,0x728e38,0x44874a,0x2b6144]
            shape([(15,75),(x-4,y+5),(x,y),(x+4,y+6)],c[random(4)],0x324739)
            line([(15,73),(x,y+3)],0xa8bc4f)
        }
        shape([(3,70),(27,70),(24,89),(7,89)],0xe57943,ink)
        box(7,74,9,86,0xffad62)
        box(1,68,29,73,ink)
        box(2,69,28,72,0xe78856)
        box(4,69,25,69,0xffcf7e)
        for (x,y,c) in [(9,96,RGB(0x904551)),(4,89,0x26756c),(7,82,0xba4b2e)] {
            box(x,y,x+31,y+7,ink)
            box(x+1,y+1,x+30,y+6,c)
            box(x+5,y+2,x+29,y+5,0xffdaa2)
            box(x+5,y+3,x+25,y+3,0xe2a566)
            box(x+2,y+2,x+2,y+4,0xffcc64)
        }
        for x in [49, 147, 203] {
            shape([(x,94),(x+18,91),(x+29,101),(x+8,104)],0xffde98,shadow)
            for i in [0,2,4] { line([(x+6+i,96+i),(x+16+i,94+i)],0xc48051) }
        }
        line([(163,103),(178,97)],ink)
        line([(164,103),(178,98)],0x22504c)
        line([(163,102),(178,96)],0xffc56b)
    }

    func ambient(_ place: Int, _ frame: Int) {
        if place >= 4 { outdoorAmbient(place, frame); return }
        for i in 0..<2 {
            for y in 0..<9 {
                let phase = (frame + y*2 + i*6) % 12
                if phase != 0 { dot(189+i*4+abs(6-phase)/3,73-y,0xffe6af) }
            }
        }
        for i in 0..<(place == 2 ? 26 : 6) {
            let x = 61 + (i*41+8)%114
            let t = (frame+i*23)%40
            if place == 2 && (x+t/10 < 158 || x+t/10 > 162) && (x+t/10 < 76 || x+t/10 > 80) {
                dot(x+t/10,15+t,0xffffff)
            } else if t < 5 {
                star(x,18+i*13%35, t==2 ? 1 : 0,0xffffc2)
            }
        }
    }

    func typewriter(_ frame: Int, machine: Int = 0) {
        let ink: RGB = 0x36232e
        // The carriage moves one pixel on a strike, then glides back.
        let stroke = KeyStroke(frame: frame)
        let advance = min(4, (frame%24+3)/4)
        let shift = 2-advance + max(0,frame%24-20)
        box(81+shift,71,121+shift,75,ink)
        box(82+shift,72,120+shift,72,0xa87857)
        box(88+shift,63,110+shift,76,ink)
        box(89+shift,64,109+shift,75,0xfff4cf)
        box(90+shift,64,108+shift,66,0xffffff)
        for y in [67,69,71] { box(91+shift,y,107+shift,y,0xc69472) }
        box(91+shift,73,98+shift+advance,73,0xc69472)
        box(82,75,120,77,ink)
        box(83,76,119,76,0x86565a)
        for x in [81+shift,120+shift] {
            box(x-2,69,x+2,77,ink)
            box(x-1,70,x+1,73,0x67505a)
        }
        switch machine {
        case 1: vintageTypewriter(stroke); return
        case 2: electricTypewriter(stroke); return
        case 3: gildedTypewriter(stroke); return
        default: break
        }
        // Enamel housing, chrome inset and brass badge.
        shape([(75,99),(78,78),(82,73),(120,73),(124,78),(127,99),(124,101),(77,101)],0x18444c,ink)
        shape([(79,94),(80,78),(83,74),(119,74),(122,78),(123,94)],0x308482)
        box(83,74,118,75,0x8ce0b8)
        box(81,78,82,93,0x62be9b)
        box(94,77,108,81,ink)
        box(95,78,107,80,0xf4bf59)
        box(98,79,104,79,0x995848)
        shape([(74,95),(80,84),(120,84),(126,95)],ink)
        for y in 0..<3 {
            for x in 0..<9 {
                let a = 81+x*5-y, b = 85+y*4+stroke.depth(x,y)
                box(a,b,a+2,b+2,0xad7657)
                box(a,b,a+2,b+1,0xffe7aa)
            }
        }
        box(71,96,126,99,ink)
        box(72,97,125,98,0x389a90)
        box(89,96,108,97,0xffca6b)
    }
}

private extension Pixels {
    func vintageTypewriter(_ stroke: KeyStroke) {
        let ink: RGB = 0x38222b, chrome: RGB = 0xf9e2c7
        // Rounded lacquer shell with two ribbon spools and chrome return lever.
        for x in [84,118] {
            oval(x,74,5,4,ink)
            oval(x,74,4,3,0xa64339)
            oval(x,73,2,1,chrome)
        }
        line([(121,76),(128,75),(132,65),(137,65)],ink)
        line([(121,75),(127,74),(131,64),(137,64)],ink)
        box(132,62,138,65,ink)
        box(133,63,137,64,chrome)
        shape([(73,96),(75,79),(80,74),(122,74),(127,79),(129,97),
               (125,102),(78,102)],0x882636,ink)
        shape([(76,92),(77,80),(82,75),(119,75),(125,80),(126,94)],0xe23a32)
        line([(78,83),(80,78),(84,76),(117,76),(122,78)],0xff9870)
        box(85,77,91,77,0xffe6ac)
        line([(76,86),(124,86)],0xffcc8b)
        oval(102,80,8,4,ink)
        oval(102,80,7,3,chrome)
        line([(98,81),(100,79),(101,81),(103,79),(105,80)],0xbc4337)
        shape([(75,97),(82,85),(120,85),(127,97)],ink)
        for row in 0...2 {
            for col in 0...8 {
                let x = 83+col*5-row, y = 87+row*4+stroke.depth(col,row)
                oval(x,y,2,1,0xd39073)
                box(x-1,y-1,x+1,y,chrome)
            }
        }
        box(71,97,130,100,ink)
        box(73,98,128,99,0xff6044)
        box(90,97,114,99,chrome)
    }

    func electricTypewriter(_ stroke: KeyStroke) {
        let ink: RGB = 0x17192e, neon: RGB = 0x78f5fb
        // Low, angular cover, illuminated touch keys and a miniature level meter.
        shape([(73,100),(73,84),(82,72),(121,72),(130,84),(130,100),
               (126,102),(77,102)],0x233057,ink)
        shape([(76,83),(83,73),(119,73),(127,83)],0x384b8f)
        line([(77,83),(84,74),(118,74),(125,83)],0x639bfd)
        box(87,75,115,81,ink)
        box(89,77,102,79,0x23677e)
        box(89,77,95+abs(5-stroke.frame%10),79,neon)
        for x in [105,108,111] { dot(x,78,neon) }
        for x in [75,124] {
            box(x,85,x+3,94,0x0b1936)
            for y in [86,89,92] { box(x+1,y,x+2,y,0x559df1) }
        }
        box(79,83,123,96,ink)
        for y in 0...2 {
            for x in 0...8 {
                let a = 81+x*5-y, b = 84+y*4+stroke.depth(x,y)
                box(a,b,a+3,b+2,0x334579)
                box(a,b,a+3,b,0x6794f6)
                dot(a+1,b+1,neon)
            }
        }
        line([(72,98),(79,98),(84,100),(119,100),(124,98),(131,98)],neon)
        box(90,96,113,98,0x6489e0)
        box(92,96,111,96,neon)
        star(127,74,2,neon)
    }

    func gildedTypewriter(_ stroke: KeyStroke) {
        let ink: RGB = 0x231a2a, gold: RGB = 0xfabb40, gleam: RGB = 0xfff8aa
        // Stepped Art Deco case, gilt sunburst, dark keys and emerald inlay.
        for x in [75,121] {
            box(x,70,x+6,100,ink)
            box(x+1,71,x+5,97,0xbc6c2c)
            box(x+2,71,x+3,95,gleam)
            oval(x+3,70,3,3,ink)
            oval(x+3,70,2,2,gold)
            dot(x+3,69,gleam)
        }
        shape([(76,98),(76,77),(84,77),(84,73),(92,73),(92,70),
               (111,70),(111,73),(119,73),(119,77),(126,77),(126,98)],gold,ink)
        box(80,78,122,95,ink)
        box(86,74,117,80,ink)
        box(93,71,110,79,ink)
        for x in stride(from:83,through:119,by:4) {
            line([(101,84),(x,73+abs(x-101)/3)],gold)
        }
        oval(101,80,6,5,ink)
        oval(101,80,5,4,gleam)
        shape([(101,76),(105,80),(101,83),(97,80)],0x11866e)
        box(100,78,101,79,0x9cffe0)
        box(77,84,125,97,0xc97a2b)
        for row in 0...2 {
            for col in 0...8 {
                let x = 81+col*5-row, y = 85+row*4+stroke.depth(col,row)
                box(x,y,x+3,y+2,ink)
                box(x+1,y,x+2,y,gleam)
            }
        }
        box(70,97,131,102,ink)
        box(71,98,130,99,gold)
        box(74,101,127,101,0xe6a641)
        box(90,96,112,98,gleam)
        for x in [71,128] { star(x,96,2,gleam) }
    }
}
