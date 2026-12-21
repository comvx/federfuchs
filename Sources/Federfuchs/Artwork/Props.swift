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

    func typewriter(_ frame: Int) {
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
