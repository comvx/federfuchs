extension Pixels {
    func fireflyGlade() {
        // Cool moonlight picks out the trunks behind a break in the canopy.
        bands([(0,0x152448),(10,0x215065),(24,0x327376),(39,0x4fa782)])
        glow(127,14,44,0x98facc,184)
        oval(127,14,8,8,0xf1ffd2)
        oval(130,12,7,7,0x7dddb8)
        for (x,y) in [(116,11),(148,13),(92,21),(121,21),(64,18)] {
            star(x,y,1,0xbff9d9)
        }
        for x in stride(from: -5, to: 221, by: 9) where x < 111 || x > 142 {
            let w = random(5)+1, top = x+random(9)-4
            shape([(x,54),(top,0),(top+w,0),(x+w,54)],0x20495b)
            line([(x+w,53),(top+w,0)],0x459180)
        }
        for x in stride(from: -2, to: 220, by: 9) {
            let y = 36+random(7)-abs(x-122)/7
            crown(x,y,8,0x1c5359,0x2b7268,0x52a576)
        }
        for x in stride(from: 0, to: 220, by: 15) where x<103 || x>142 {
            crown(x,2+random(5),13,0x102d43,0x155151,0x308464)
        }
        // Mossy basalt supporting a pool and a split waterfall.
        shape([(0,30),(48,36),(67,48),(108,46),(131,43),(143,32),(151,31),
               (156,26),(182,26),(197,20),(219,20),(219,59),(0,59)],0x123248)
        for (x,y,w) in [(124,44,16),(137,37,8),(145,30,12),(155,24,20),
                        (178,22,12),(188,30,15),(192,42,12),(117,53,26),(42,45,24)] {
            shape([(x,y+4),(x+3,y),(x+w-1,y),(x+w,y+13),(x+1,y+15)],0x285063)
            box(x+2,y+3,x+w-3,y+8,0x2f6470)
            box(x,y,x+w,y+4,0x17534c)
            box(x+1,y-1,x+w,y+1,0x5ca953)
            for i in 0..<w { box(x+i,y,x+i,y+random(5),0x328350) }
            box(x+2,y-1,x+w/2,y-1,0x99d55a)
        }
        for x in stride(from: 20, through: 113, by: 12) {
            crown(x,53+random(4),8,0x143349,0x164b4a,0x286c56)
        }
        box(0,56,219,60,0x134353)
        shape([(154,25),(178,25),(178,39),(181,56),(149,56),(154,38)],0x28aece)
        for (x,w,c) in [(155,3,RGB(0x86f5ed)),(163,5,0x56dcea),(171,2,0x9ffaf7)] {
            shape([(x,25),(x+w,25),(x+w,41),(x+w+1,55),(x-2,55),(x,38)],c)
        }
        box(154,25,177,26,0xc8fff5)
        oval(165,57,29,3,0x46d6d4)
        for x in stride(from: 147, to: 184, by: 4) {
            oval(x,55,3,random(4)+1,0x9dfaf2)
        }
        oval(165,58,21,1,0xc8ffff)
        glow(163,56,18,0xaffffe,72)
        for x in 153...178 {
            box(x,25,x,25+random(4),0x95ebed)
        }
        reflectWater(60,to:82,tint:0x09798c,depth:90)
        for _ in 0..<46 {
            let x = random(216), y = 62+random(17)
            box(x,y,x+random(8),y,0x299d9b)
        }
        // Twisted, old trees frame the foreground.
        let bark: RGB = 0x191d35
        shape([(0,0),(23,0),(18,27),(25,19),(40,15),(51,0),(58,0),(45,19),
               (32,23),(23,36),(27,61),(41,76),(7,73),(0,79)],bark)
        shape([(14,0),(19,0),(15,25),(19,38),(17,50),(24,66),(11,56),(13,36),(8,19)],0x34324b)
        line([(21,0),(16,23),(20,33),(25,60),(38,74)],0x43655a)
        shape([(219,0),(206,0),(207,24),(197,14),(200,2),(195,0),(193,16),
               (204,30),(199,63),(186,75),(219,80)],bark)
        shape([(210,17),(214,28),(210,55),(216,63),(205,59)],0x34324b)
        for (x,y,r) in [(7,56,8),(22,68,12),(40,74,12),(209,61,11),(197,71,10),
                        (16,0,19),(39,6,13),(61,0,15),(185,0,12),(213,10,18)] {
            crown(x,y,r,0x0e3440,0x14604c,0x348647)
        }
        for (x,h) in [(34,40),(41,34),(52,21),(79,15),(182,15),(203,40)] {
            box(x,0,x,h,0x092f39)
            for y in stride(from: h, through: 4, by: -4) {
                let a = x + (y%8<4 ? 2 : -2)
                oval(a,y,1,2,0x2a8b52)
                dot(a,y-1,0x87c954)
            }
        }
        mossBank()
    }

    private func mossBank() {
        box(0,80,219,110,0x11453d)
        oval(103,90,100,13,0x317745)
        oval(99,88,84,12,0x5e973e)
        oval(100,94,69,6,0x163942)
        for _ in 0..<70 {
            let x = random(220), y = 90+random(12)
            box(x,y,x+1,y,0x295738)
        }
        for _ in 0..<190 {
            let x = random(220), y = 80+random(26)
            if y < 90 || y > 99 || x < 34 || x > 164 {
                line([(x-1,y-1),(x,y+1),(x+1,y-2)],random(2) == 1 ? 0x70b442 : 0x298449)
            }
        }
        for (x,y,r) in [(15,73,11),(27,84,7),(6,90,6),(193,76,10),(206,89,7),(172,88,6)] {
            oval(x,y+r,r/2,r,0x232139)
            oval(x,y+r,r/3,r-1,0xe2b68b)
            box(x-1,y+1,x,y+r+1,0xffefb1)
            oval(x,y,r,r*2/3,0x492135)
            oval(x,y-1,r-1,r*2/3-1,0xca3650)
            oval(x-1,y-2,r-3,r/3,0xf35a44)
            oval(x-r/3,y-r/3,1,1,0xffe9ad)
            box(x+2,y-1,x+3,y,0xffc675)
            box(x-r+2,y+2,x+r-2,y+3,0xffaa6c)
            glow(x,y+5,r+2,0xffad46,118)
        }
        for x in stride(from: 0, through: 220, by: 5) {
            let b = 102+random(11)
            shape([(x-4,110),(x-2,b),(x+1,107),(x+5,b-3),(x+4,110)],0x0d2836)
        }
    }

    func gladeMotion(_ frame: Int) {
        for i in 0..<9 {
            let x = 155+7*i%22, y = 27+(frame*2+11*i)%25
            box(x,y,x,y+2,0xcdfff2)
        }
        for i in 0..<4 {
            let x = 147+i*9, y = 54-(frame+2*i)%4
            dot(x,y,0xf2ffff)
            let n = (frame+5*i)%9
            box(x-n,60+n,x+n,60+n,0x86e7e8)
        }
        fireflies([(4,25),(46,31),(29,56),(15,42),(64,14),(104,12),(121,37),
                   (143,45),(183,34),(195,53),(212,21),(166,79),(188,64),(199,103),
                   (32,93),(51,103),(3,65)],frame)
    }
}
