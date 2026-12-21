extension Pixels {
    func crystalCave() {
        bands([(0,0x130f38),(17,0x231b56),(27,0x302579),(36,0x423696),(45,0x645ec0),(53,0x403b9d)])
        for x in stride(from: 0, to: 225, by: 6) {
            let d = random(26)+4
            shape([(x-12,0),(x,d),(x+5,0)],0x211548)
            shape([(x-4,0),(x,d),(x+5,0)],0x33205d)
            shape([(x-9,55),(x,54-random(18)),(x+7,55)],0x363377)
        }
        for _ in 0..<110 { dot(random(220),random(55),0x8d8cec) }
        // A narrow, luminous cascade runs down the rear wall.
        glow(149,34,41,0x46b7f6,145)
        box(140,6,156,53,0x348ed1)
        for x in [140,143,144,148,150,154,156] { box(x,6,x,54,0x79e0f7) }
        shape([(0,0),(219,0),(219,20),(186,10),(163,20),(155,7),(142,9),(139,15),
               (127,7),(100,15),(55,8),(50,17),(40,12),(0,21)],0x140f33)
        for (x,y,w,h) in [(10,47,61,0),(208,38,55,1),(178,45,33,0),(42,45,26,1),(102,45,40,0)] {
            glow(x,y,w,h == 0 ? 0x49c7ff : 0xb853ff,161)
        }
        for (x,y,w,h,l) in [(8,57,9,34,-13),(16,57,11,51,9),(24,57,8,39,15),
                            (34,58,6,22,11),(71,54,4,22,3),(82,54,6,32,7),(117,54,6,22,6),
                            (200,57,10,49,-9),(188,58,7,29,-14),(209,58,10,42,10),
                            (171,56,5,17,-5),(160,9,4,-16,2),(51,6,5,-21,-6),(123,6,4,-12,-1)] {
            prism(x,y,w,h,l,violet:w % 2 == 0)
        }
        for x in stride(from: 0, to: 220, by: 4) {
            oval(x,57,6,random(4)+1,0x211646)
            if (131...161).contains(x) { oval(x,55,5,random(3)+2,0xaaffff) }
        }
        // Mirror the cached cliffs with short horizontal offsets per scanline.
        for y in 58...80 {
            let drift = random(5)-2
            for x in 0..<220 {
                let source = (57 - (y-58)*2)*220 + min(219,max(0,x+drift))
                dot(x,y,blend(buffer[source],0x141844,91+(y-58)*4))
            }
            for _ in 0...4 {
                let x = random(220)
                box(x,y,x+random(9),y,random(2) == 0 ? 0x524caa : 0x225692)
            }
        }
        for (x,y,w,h,l) in [(2,86,10,37,1),(12,84,6,22,8),(213,84,9,41,-9),(218,83,7,20,4)] {
            prism(x,y,w,h,l,violet:h > 25)
        }
        box(0,80,219,110,0x190f39)
        box(0,81,219,101,0x514084)
        box(0,81,219,82,0xaa91f1)
        for x in stride(from: 0, to: 224, by: 14) {
            shape([(x,101),(x+8,110),(x+14,101)],0x403884,0x292258)
            line([(x,101),(x+5,106),(x+8,104)],0x856ae1)
        }
        box(0,101,219,101,0x87e6fc)
        for i in 0...8 {
            let x = i*26
            line([(x-15,99),(x+3,84),(x+15,84),(x+4,88),(x-3,89)],0x66559c)
        }
        for (x,y,w) in [(11,92,3),(33,98,5),(201,96,5),(213,92,3),(168,87,3)] {
            shape([(x-w,y),(x,y-w),(x+w,y),(x,y+2)],0x46b8f9,0x392465)
            line([(x-w,y),(x,y-w),(x,y)],0xb4ffff)
        }
        oval(98,94,74,6,0x33225d)
        oval(101,94,63,4,0x1c1546)
        for (x,y,w,h,l) in [(10,96,5,14,-8),(17,96,6,23,3),(25,96,4,11,6)] {
            prism(x,y,w,h,l,violet:h == 14)
        }
        // An alchemist's round-bottomed flask.
        oval(190,96,17,3,0x2d1d61)
        glow(190,85,23,0x00edff,108)
        oval(190,87,10,10,0x18143d)
        oval(190,87,9,9,0x8bc7fb)
        box(186,71,194,82,0x18143d)
        box(187,72,193,82,0xacfaff)
        box(189,71,192,82,0x3669c6)
        box(185,71,195,73,0xd6faff)
        box(187,68,193,71,0x55305d)
        box(188,69,192,71,0xf1a458)
        oval(190,87,8,8,0x254ba0)
        oval(190,89,8,6,0x18ceda)
        oval(190,86,8,2,0x94fffc)
        box(183,83,184,87,0xffffff)
        dot(193,91,0xffffff)
    }

    private func prism(_ x:Int, _ y:Int, _ w:Int, _ h:Int, _ lean:Int, violet:Bool) {
        let top = (x+lean,y-h), a = x+lean*2/3, b = y-h*2/3
        let left = (a-w,b), right = (a+w,b-1), ridge = (a+1,b+3), foot = (x+1,y)
        shape([top,left,(x-w,y),(x+w,y),right],violet ? 0x6141ce : 0x284eaa,0x242058)
        shape([top,left,ridge],violet ? 0xffc4ff : 0xc7ffff)
        shape([top,right,ridge],violet ? 0xc077ff : 0x64eaff)
        shape([ridge,left,(x-w,y),foot],violet ? 0x9956f2 : 0x268ced)
        shape([left,ridge,foot],violet ? 0xe487ff : 0x32dcfd)
        line([foot,ridge,top,left],0xf2fbff)
        line([ridge,right],0xb7f7ff)
    }

    func caveShimmer(_ t: Int) {
        for (i,p) in [(26,7),(38,24),(10,45),(47,27),(124,31),(165,39),(191,9),(177,32),(208,24),(195,89),(20,74)].enumerated() {
            fairySpark(p.0,p.1,t+7*i,0xe4fcff)
        }
        for i in 0..<7 {
            let y = 11+(t*3+i*14)%40
            let x = 141+i*2
            box(x,y,x,y+3,0xd5ffff)
        }
        for i in 0..<9 {
            let x = 22*i + (t/2+i*9)%20
            let y = 58+(i*7+t/5)%20
            box(x,y,x+5,y,0x78c4ef)
        }
    }
}
