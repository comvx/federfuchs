extension Pixels {
    func journeyShip() {
        let ink: RGB = 0x3e2432
        bands([(0,0x1879bd),(8,0x1b91ce),(18,0x48b0de),(26,0x62c8e2),
               (35,0x9adfe1),(44,0xccead9),(48,0x19588b),(52,0x1b73a3),
               (58,0x218eb0),(63,0x20aabd),(68,0x31bdc3)])
        for (x,y) in [(22,32),(83,25),(151,39),(211,22)] {
            cumulus(x,y,0xffffef,0xcbf2f2)
        }
        for (x,y) in [(40,8),(68,31),(132,15),(192,11)] {
            box(x-10,y,x+8,y,0xd1f8ed)
            box(x-3,y+2,x+16,y+2,0xd1f8ed)
        }
        // Breakers ring steep volcanic islands on the trade-wind route.
        for (x,y) in [(39,32),(145,34),(193,37)] {
            shape([(x-23,48),(x-12,43),(x-7,y+6),(x,y),(x+3,y+4),
                   (x+8,y+2),(x+14,43),(x+22,48)],0x19687b)
            shape([(x-19,48),(x-8,42),(x,y),(x+3,y+8),(x+2,45)],0x38a286)
            oval(x,48,21,1,0xffda8a)
            for i in -4...4 {
                oval(x+i*4,46-random(2),3,1+random(2),i%2==0 ? 0x217450 : 0x81b839)
            }
            box(x-21,50,x+17,50,0xd7fff2)
        }
        for i in 0..<62 {
            let x = random(220), y = 50+random(15)
            box(x,y,x+random(7),y,i%3==0 ? 0x70e9dd : 0x126594)
        }
        // Mainmast, yards and a wide sunlit canvas sail billowing to port.
        box(0,3,120,7,ink)
        box(0,4,119,5,0xa05939)
        shape([(0,7),(109,7),(93,14),(62,22),(44,32),(30,44),(0,59)],0xd48249,ink)
        shape([(0,8),(98,8),(61,18),(41,26),(24,42),(0,54)],0xffd283)
        shape([(0,8),(75,8),(48,16),(26,29),(0,46)],0xfff7ce)
        for x in [13,31,53,78,98] {
            line([(x,6),(x-31,22),(x-50,37)],0xd79250)
            box(x-2,3,x,8,0xf8c994)
        }
        shape([(175,2),(219,2),(219,40),(210,35),(185,29)],0xeaa55e,ink)
        shape([(177,4),(219,4),(219,31),(206,29),(185,24)],0xffefb1)
        line([(194,4),(201,29)],0xe5a555)
        line([(211,4),(218,33)],0xe5a555)
        box(166,0,178,80,ink)
        box(167,0,177,78,0x945031)
        box(167,0,170,78,0xe78141)
        box(171,0,172,78,0xffbc60)
        for y in [6,34,58] {
            box(165,y,179,y+3,ink)
            box(166,y+1,178,y+2,0xe9984c)
        }
        // A crow's nest with a tiny gull on the railing.
        for x in stride(from: 156, through:188, by:8) {
            box(x,19,x+1,28,ink)
        }
        box(154,19,190,21,ink)
        box(155,19,189,19,0xffb857)
        shape([(154,26),(190,26),(184,33),(160,33)],0xa94f32,ink)
        box(155,27,189,27,0xffb146)
        box(160,30,184,30,0x603037)
        oval(185,16,4,2,ink)
        oval(185,15,4,2,0xffffe7)
        oval(183,14,2,2,0xffffe7)
        dot(182,13,ink)
        box(179,14,181,14,0xff9029)
        line([(184,16),(189,15),(191,13)],0x517497)
        // Ropes, ladder, and varnished gunwale.
        for x in [12,36] { line([(x,0),(x-18,76)],ink) }
        for i in 0...9 {
            line([(12-i*2,i*8),(36-i*2,i*8)],ink)
            line([(12-i*2,i*8+1),(36-i*2,i*8+1)],0xb6703e)
        }
        line([(168,4),(116,66)],ink)
        line([(169,4),(117,66)],0xf6b963)
        line([(178,7),(216,68)],ink)
        line([(179,7),(217,68)],0xbc6835)
        for x in stride(from: 1, through:219, by:24) {
            box(x,66,x+7,81,ink)
            box(x+1,67,x+6,79,0x9b5336)
            box(x+1,67,x+2,79,0xf89740)
        }
        box(0,63,219,69,ink)
        box(0,64,219,67,0xa65836)
        box(0,64,219,65,0xf4a455)
        for x in stride(from: 5, through:219, by:24) { dot(x,67,0xfcd679) }
        planks(0xbf7141,0x9a5131,0xffbc68,0x603037)
        // Eight-spoke wheel with turned mahogany grips and brass pins.
        box(12,60,22,88,ink)
        box(13,60,19,86,0x914035)
        for (dx,dy) in [(0,27),(19,19),(27,0),(19,-19)] {
            for i in -2...2 {
                let u = abs(dy)>abs(dx) ? i : 0
                let v = abs(dy)>abs(dx) ? 0 : i
                let color: RGB = abs(i)==2 ? ink : i<0 ? 0xffb755 : 0x92442f
                line([(17-dx+u,63-dy+v),(17+dx+u,63+dy+v)],color)
            }
            for sign in [-1,1] {
                let x = 17+sign*dx, y = 63+sign*dy
                oval(x,y,3,3,ink)
                oval(x,y,2,2,0xd77132)
                dot(x-1,y-1,0xffdd78)
            }
        }
        for x in -21...21 {
            for y in -21...21 {
                let r = x*x+y*y
                guard (225...441).contains(r) else { continue }
                let tone: RGB = r<263 || r>392 ? ink : r>332 ? 0xe18d3e : 0xa35331
                dot(17+x,63+y,tone)
            }
        }
        oval(17,63,8,8,ink)
        oval(17,63,6,6,0xf09b39)
        oval(17,63,4,4,0xffdd77)
        oval(17,63,2,2,0x9b5534)
        // A coil of hemp rope beside the wheel.
        for y in [97,94,91] {
            for x in -14...14 {
                let a = 4 - x*x/49
                box(18+x,y-a-1,18+x,y-a+1,0x5a302d)
                box(18+x,y+a-1,18+x,y+a+1,0x5a302d)
                dot(18+x,y-a,x%3==0 ? 0xd47537 : 0xffd583)
                dot(18+x,y+a,x%3==0 ? 0xd47537 : 0xffd583)
            }
        }
        line([(6,95),(14,101),(32,103),(41,102),(45,99)],ink)
        line([(6,94),(14,100),(32,102),(41,101),(45,98)],0xffce7d)
        // A cache of doubloons, gems and a pearl necklace.
        oval(190,97,28,4,0x683331)
        shape([(171,76),(171,65),(175,60),(204,60),(209,65),(209,76)],0x993837,ink)
        box(174,65,206,76,0x5a2230)
        for x in [175,201] { box(x,61,x+2,77,0xf3ac43) }
        box(175,61,204,62,0xffcd6a)
        for _ in 0..<28 {
            let x = 175+random(31), y = 71+random(10)
            oval(x,y,3,2,0xc46926)
            oval(x,y-1,3,1,0xffd447)
            box(x-1,y-2,x+1,y-2,0xfff383)
        }
        shape([(184,72),(187,68),(191,68),(194,72),(189,78)],0xef355d,ink)
        line([(185,71),(190,71),(189,75)],0xffaba0)
        box(170,78,210,95,ink)
        box(171,79,209,94,0x99442e)
        for y in [79,84,89] { box(171,y,209,y,0xdf7945) }
        for x in [174,202] {
            box(x,78,x+4,95,ink)
            box(x+1,79,x+3,94,0xfda940)
            box(x+1,79,x+1,94,0xffdf75)
        }
        box(184,78,196,87,ink)
        box(185,79,195,86,0xe9a336)
        oval(190,81,1,1,ink)
        box(190,82,190,84,ink)
        for (x,y) in [(199,76),(199,79),(198,82),(200,85),(203,87),(206,86),(208,83),(207,80),(207,77)] {
            oval(x,y,1,1,0xffffe7)
            dot(x,y+1,0x93d4cf)
        }
    }

    func journeyShipMotion(_ frame: Int) {
        let ink: RGB = 0x271c37
        // A rippling black pennant with a pearl-white skull.
        for i in 0..<34 {
            let y = 3 + abs((i+frame)%18-9)/3
            let height = 15 - max(0,7-i)
            let x = 132+i
            box(x,y,x,y+height,ink)
            if i%12==4 { box(x,y+1,x,y+height-1,0x423459) }
        }
        let y = 10 + abs((frame+15)%18-9)/3
        oval(149,y-1,5,4,0xfffaca)
        box(146,y+2,152,y+4,0xfffaca)
        for x in [146,151] { box(x,y-1,x+1,y,ink) }
        for x in [148,150] { dot(x,y+4,ink) }
        birds(109,19,frame,0x24506c)
        // Small bright crests slide past between the rigging and the horizon.
        for i in 0..<22 {
            let x = 43 + (i*53+frame)%118, y = 51+i*3%11
            let w = abs((i+frame)%13-6)
            guard abs(x-(168-(y-4)*52/62)) > w+2 else { continue }
            box(x-w,y,x+w,y,i%2==0 ? 0xceffef : 0x4ed9db)
            if w>4 { box(x-2,y-1,x+1,y-1,0xb2f9ed) }
        }
        for (x,y,shift) in [(181,72,0),(190,68,9),(201,74,17)] {
            let t = (frame+shift)%24
            if t<5 { star(x,y,t==2 ? 1 : 0,0xffffdd) }
        }
    }
}
