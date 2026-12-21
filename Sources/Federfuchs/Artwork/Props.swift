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
        let shift = 6 - frame % 6
        // Carriage, platen and paper.
        box(111+shift,64,151+shift,68,ink)
        box(112+shift,65,150+shift,65,0xa87857)
        box(119+shift,51,145+shift,70,ink)
        box(120+shift,52,144+shift,68,0xfff4cf)
        box(121+shift,52,143+shift,53,0xffffff)
        for y in [56,58,60] { box(123+shift,y,140+shift,y,0xc69472) }
        box(123+shift,62,131+shift+frame%6,62,0xc69472)
        box(112,65,150,73,ink)
        box(113,66,149,66,0x86565a)
        for x in [111+shift,150+shift] {
            box(x-2,62,x+2,70,ink)
            box(x-1,63,x+1,66,0x67505a)
        }
        switch machine {
        case 1: vintageTypewriter(); return
        case 2: electricTypewriter(frame); return
        case 3: gildedTypewriter(); return
        default: break
        }
        // Enamel housing, chrome inset and brass badge.
        shape([(105,95),(108,74),(112,69),(150,69),(154,74),(157,95),(154,97),(107,97)],0x18444c,ink)
        shape([(109,90),(110,74),(113,70),(149,70),(152,74),(153,90)],0x308482)
        box(113,70,148,71,0x8ce0b8)
        box(111,74,112,89,0x62be9b)
        box(124,73,138,77,ink)
        box(125,74,137,76,0xf4bf59)
        box(128,75,134,75,0x995848)
        shape([(104,91),(110,80),(150,80),(156,91)],ink)
        for y in 0..<3 {
            for x in 0..<9 {
                let a = 111+x*5-y, b = 81+y*4
                box(a,b,a+2,b+2,0xad7657)
                box(a,b,a+2,b+1,0xffe7aa)
            }
        }
        box(101,92,156,95,ink)
        box(102,93,155,94,0x389a90)
        box(119,92,138,93,0xffca6b)
    }
}

private extension Pixels {
    func vintageTypewriter() {
        let ink: RGB = 0x38222b, chrome: RGB = 0xf9e2c7
        // Rounded lacquer shell with two ribbon spools and chrome return lever.
        for x in [114,148] {
            oval(x,70,5,4,ink)
            oval(x,70,4,3,0xa64339)
            oval(x,69,2,1,chrome)
        }
        line([(151,71),(157,70),(161,60),(167,60)],ink)
        box(162,58,168,61,ink)
        box(163,59,167,60,chrome)
        shape([(103,92),(105,75),(110,70),(152,70),(157,75),(159,93),
               (155,98),(108,98)],0x882636,ink)
        shape([(106,88),(107,76),(112,71),(149,71),(155,76),(156,90)],0xe23a32)
        line([(108,79),(110,74),(114,72),(147,72),(152,74)],0xff9870)
        box(115,73,121,73,0xffe6ac)
        line([(106,82),(154,82)],0xffcc8b)
        oval(132,76,8,4,ink)
        oval(132,76,7,3,chrome)
        line([(128,77),(130,75),(131,77),(133,75),(135,76)],0xbc4337)
        shape([(105,93),(112,81),(150,81),(157,93)],ink)
        for row in 0...2 {
            for col in 0...8 {
                let x = 113+col*5-row, y = 83+row*4
                oval(x,y,2,1,0xd39073)
                box(x-1,y-1,x+1,y,chrome)
            }
        }
        box(101,93,160,96,ink)
        box(103,94,158,95,0xff6044)
        box(120,93,144,95,chrome)
    }

    func electricTypewriter(_ frame: Int) {
        let ink: RGB = 0x17192e, neon: RGB = 0x78f5fb
        // Low, angular cover, illuminated touch keys and a miniature level meter.
        shape([(103,96),(103,80),(112,68),(151,68),(160,80),(160,96),
               (156,98),(107,98)],0x233057,ink)
        shape([(106,79),(113,69),(149,69),(157,79)],0x384b8f)
        line([(107,79),(114,70),(148,70),(155,79)],0x639bfd)
        box(117,71,145,77,ink)
        box(119,73,132,75,0x23677e)
        box(119,73,125+frame%6,75,neon)
        for x in [135,138,141] { dot(x,74,neon) }
        for x in [105,154] {
            box(x,81,x+3,90,0x0b1936)
            for y in [82,85,88] { box(x+1,y,x+2,y,0x559df1) }
        }
        box(109,79,153,92,ink)
        for y in 0...2 {
            for x in 0...8 {
                let a = 111+x*5-y, b = 80+y*4
                box(a,b,a+3,b+2,0x334579)
                box(a,b,a+3,b,0x6794f6)
                dot(a+1,b+1,neon)
            }
        }
        line([(102,94),(109,94),(114,96),(149,96),(154,94),(161,94)],neon)
        box(120,92,143,94,0x6489e0)
        box(122,92,141,92,neon)
        star(157,70,2,neon)
    }

    func gildedTypewriter() {
        let ink: RGB = 0x231a2a, gold: RGB = 0xfabb40, gleam: RGB = 0xfff8aa
        // Stepped Art Deco case, gilt sunburst, dark keys and emerald inlay.
        for x in [105,151] {
            box(x,66,x+6,96,ink)
            box(x+1,67,x+5,93,0xbc6c2c)
            box(x+2,67,x+3,91,gleam)
            oval(x+3,66,3,3,ink)
            oval(x+3,66,2,2,gold)
            dot(x+3,65,gleam)
        }
        shape([(106,94),(106,73),(114,73),(114,69),(122,69),(122,66),
               (141,66),(141,69),(149,69),(149,73),(156,73),(156,94)],gold,ink)
        box(110,74,152,91,ink)
        box(116,70,147,76,ink)
        box(123,67,140,75,ink)
        for x in stride(from:113,through:149,by:4) {
            line([(131,80),(x,69+abs(x-131)/3)],gold)
        }
        oval(131,76,6,5,ink)
        oval(131,76,5,4,gleam)
        shape([(131,72),(135,76),(131,79),(127,76)],0x11866e)
        box(130,74,131,75,0x9cffe0)
        box(107,80,155,93,0xc97a2b)
        for row in 0...2 {
            for col in 0...8 {
                let x = 111+col*5-row, y = 81+row*4
                box(x,y,x+3,y+2,ink)
                box(x+1,y,x+2,y,gleam)
            }
        }
        box(100,93,161,98,ink)
        box(101,94,160,95,gold)
        box(104,97,157,97,0xe6a641)
        box(120,92,142,94,gleam)
        for x in [101,158] { star(x,92,2,gleam) }
    }
}
