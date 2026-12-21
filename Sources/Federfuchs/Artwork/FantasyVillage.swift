extension Pixels {
    func toadstoolVillage() {
        bands([(0,0x261840),(9,0x392356),(17,0x56316d),(24,0x6f3974),(31,0x924879),
               (37,0xc65f81),(42,0xe58081),(48,0xffaa74),(56,0x74456b),(62,0x352949)])
        for _ in 0..<123 { dot(random(220),random(46),0xf5baa3) }
        glow(137,17,21,0xffb668,107)
        oval(137,17,9,9,0xffe6ab)
        oval(141,13,8,8,0x62376c)
        for x in stride(from: 0, to: 224, by: 8) {
            let y = 25+random(25)
            for i in 0...3 {
                let w = 4+i*2, a = y+i*7
                shape([(x,a),(x-w,a+11),(x+w,a+11)],0x462244)
            }
        }
        for (x,y) in [(16,32),(103,45),(33,52),(148,49),(215,52)] {
            oval(x,y,14,6,0x271d35)
            oval(x,y-4,13,8,0x90344b)
            box(x-6,y+1,x+6,y+20,0x6a3757)
            box(x-3,y+4,x+3,y+11,0xffbd66)
            box(x,y+4,x,y+11,0x7d393e)
            for i in [0,6,11] { oval(x+i-8,y-7+i%5,1,1,0xf1a579) }
        }
        for x in stride(from: 0, to: 228, by: 5) {
            oval(x,73,10,6+random(10),0x312038)
            oval(x,73,7,4+random(7),0x2e4840)
        }
        mushroomInn(25,42,27)
        mushroomInn(186,38,32)
        for s in [0,1] {
            let x = s*219, d = 1-s*2
            shape([(x,0),(x+8*d,0),(x+4*d,53),(x+10*d,79),(x,83)],0x25192e)
        }
        for x in stride(from: 0, to: 227, by: 7) {
            let y = random(5)-3
            oval(x,y,9,5,0x21182c)
            oval(x+2,y+3,4,1,0x463145)
        }
        for x in stride(from: 0, to: 228, by: 4) {
            if abs(x-25) < 9 || abs(x-186) < 9 { continue }
            oval(x,81,8,5+random(5),0x242037)
            oval(x,80,7,3+random(5),0x586136)
            box(x,73+random(7),x+1,79,0x8d9948)
        }
        // A sagging strand of lanterns under the bough.
        var last = (0,0)
        for x in 0..<220 {
            let a = x%110-55
            let y = 9-a*a/340
            line([last,(x,y)],0x2b172a)
            if x%18 == 6 && x != 132 {
                glow(x,y+5,9,0xffa03c,91)
                box(x,y,x,y+3,0x381728)
                oval(x,y+5,2,3,0xb95034)
                box(x-1,y+3,x+1,y+6,0xffbd45)
                box(x,y+4,x,y+6,0xfff096)
            }
            last = (x,y)
        }
        planks(0xa65738,0x7d3a35,0xe78745,0x3e2030)
        for (x,y,w) in [(10,96,9),(23,97,7),(14,102,5),(213,101,8)] {
            oval(x,y,w,2,0x3d2231)
            box(x-2,y-w,x+2,y-2,0xffdd93)
            box(x+1,y-w,x+2,y-2,0xcd7b54)
            oval(x,y-w,w,w/2,0x5b2333)
            oval(x,y-w-2,w-1,w/2,0xf94632)
            oval(x-2,y-w-4,2,1,0xffe5af)
            dot(x+3,y-w-2,0xffe5b0)
        }
        // A glass jar with fireflies caught among a few leaves.
        oval(186,96,15,3,0x522338)
        box(177,74,195,96,0x381930)
        box(178,75,194,95,0xf9a469)
        box(179,76,193,94,0x58354c)
        box(180,71,192,75,0x331d30)
        box(181,72,191,74,0xb85e37)
        box(179,74,193,74,0xe9a23e)
        box(180,78,181,84,0xffd397)
        glow(186,86,15,0xfeae28,146)
        line([(179,91),(186,94),(191,89)],0x38412c)
        oval(190,91,2,1,0xb3af39)
    }

    private func mushroomInn(_ x:Int, _ y:Int, _ w:Int) {
        shape([(x-15,y),(x+16,y),(x+14,y+15),(x+20,74),(x-19,74),(x-14,y+16)],0xc77b52,0x4a2133)
        shape([(x-10,y),(x+12,y),(x+11,y+15),(x+14,70),(x-14,71),(x-12,y+16)],0xffc781)
        oval(x,y+3,21,7,0xa25342)
        // Draw just the upper half of each ellipse to leave space for the gills.
        func cap(_ cx:Int, _ cy:Int, _ r:Int, _ h:Int, _ color:RGB) {
            for i in -h...0 {
                let t = Double(i)/(Double(h)+0.4)
                let span = Int((Double(r)+0.4)*(1-t*t).squareRoot())
                box(cx-span,cy+i,cx+span,cy+i,color)
            }
        }
        cap(x,y,w,w*2/3+3,0x521d34)
        cap(x,y-1,w-2,w*2/3+1,0xbe273d)
        cap(x-3,y-3,w-6,w/2+4,0xf14339)
        oval(x-6,y-13,w-14,7,0xff7250)
        for (i,j,r) in [(-22,-4,3),(-14,-14,4),(-5,-6,3),(0,-18,4),(10,-12,3),(18,-5,4)] {
            oval(x+i,y+j,r,r-1,0xffe2ae)
            dot(x+i-1,y+j-1,0xfff9c0)
        }
        for a in -w...w {
            let lip = y+a*a/420-2
            box(x+a,lip,x+a,lip+1,0x6e2333)
            box(x+a,lip+2,x+a,y+4,0xf39d63)
            if a%4 == 0 { line([(x+a,lip+2),(x+a*3/4,y+5)],0xb65e45) }
        }
        line([(x-w,y+4),(x-8,y+7),(x+9,y+7),(x+w,y+4)],0x6b2930)
        line([(x-w,y+4),(x-w,y),(x-w+1,y-3)],0x5f1d31)
        line([(x+w,y+4),(x+w,y),(x+w-1,y-3)],0x5f1d31)
        for a in [x-8,x+8] {
            glow(a,y+16,12,0xffca40,109)
            oval(a,y+16,5,5,0x6f3036)
            oval(a,y+16,4,4,0xffec71)
            box(a-4,y+16,a+4,y+16,0xae4a30)
            box(a,y+12,a,y+20,0xae4a30)
        }
        oval(x,68,6,7,0x542438)
        box(x-6,67,x+6,75,0x542438)
        oval(x,68,5,6,0x913f35)
        box(x-5,68,x+5,74,0x913f35)
        for i in [-3,0,3] { box(x+i,65,x+i,73,0x6c2d31) }
        box(x+3,68,x+4,69,0xffce55)
        for h in [0,3] {
            box(x-7-h,75+h,x+7+h,77+h,0x3c2136)
            box(x-6-h,75+h,x+6+h,75+h,0xe47f4c)
        }
    }

    func villageLights(_ t: Int) {
        for i in 0..<22 {
            let a = (i*53+6)%212 + abs((t+i)%16-8)/2
            let b = 77-(i*29+t/2)%60
            if (i+t)%12 < 4 { continue }
            if (i+t)%12 < 7 { star(a,b,1,0xffbc43) }
            dot(a,b,0xffff99)
        }
        for i in 0..<4 {
            let x = 183+i*2+abs((t+i*3)%12-6)/2
            let y = 90-(t+i*4)%12
            fairySpark(x,y,t+i*4,0xffef44)
        }
        fairySpark(123,25,t,0xffebc2)
    }
}
