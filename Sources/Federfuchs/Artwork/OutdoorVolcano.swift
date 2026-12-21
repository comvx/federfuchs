extension Pixels {
    func caldera() {
        bands([(0,0x58327d),(5,0x8e3d96),(11,0xc14b93),(16,0xe65688),
               (21,0xf76c7b),(26,0xff8757),(35,0xffaf54),(42,0xffdb73),
               (49,0xbf4371),(53,0x92346c),(57,0x763575),(64,0x54356c),
               (72,0x372555)])
        glow(53,29,44,0xffbc58,144)
        oval(53,31,16,16,0xffcc55)
        oval(53,31,14,14,0xfff690)
        for (x,y) in [(21,31),(62,38),(77,20),(124,36),(210,17),(92,6)] {
            box(x-18,y,x+18,y,0xff9b61)
            box(x-7,y-1,x+14,y-1,0xff9b61)
            box(x-6,y+1,x+9,y+1,0xffc264)
        }
        shape([(0,38),(27,41),(38,46),(49,48),(0,49)],0xae4270)
        shape([(78,49),(90,42),(103,44),(114,35),(149,50)],0xab416b)
        for _ in 0..<135 {
            let x = random(220), y = 49+random(26)
            box(x,y,x+random(11),y,y < 60 ? 0xf66b77 : 0x8e467a)
        }
        for y in 49...72 {
            let x = 53+random(8)-4, w = 4+random(16)
            box(x-w,y,x+w,y,0xfc8763)
            box(x-w/2,y,x+w/2,y,0xffde71)
        }
        // A dark ridge rises straight out of the strait. The pale lip
        // of the crater separates the plume from the three lava channels.
        shape([(114,52),(133,44),(144,37),(154,29),(161,21),(175,21),
               (181,29),(192,37),(203,44),(219,48),(219,54),(123,54)],0x382352)
        shape([(117,51),(145,37),(161,21),(169,22),(163,30),(150,39),
               (144,41),(136,50)],0x863458)
        shape([(147,48),(163,29),(165,37),(153,45)],0x5a2a54)
        shape([(172,24),(179,34),(198,48),(185,46),(177,40)],0x6b2951)
        shape([(142,55),(162,47),(176,46),(203,51),(211,55)],0x281e45)
        // Layers of ash catch the red light of the lava from below.
        for (x,y,r) in [(166,19,4),(168,16,6),(177,12,8),(169,9,7),
                        (184,6,10),(195,6,7),(204,0,7),(174,1,10)] {
            oval(x,y,r,r,0xb43e64)
            oval(x,y-1,r,r-1,0x712856)
            oval(x+1,y-3,r-1,r-2,0x4a2355)
        }
        glow(168,22,20,0xff4e27,197)
        oval(168,22,8,2,0xff5e2f)
        oval(168,21,7,1,0xfff277)
        for stream in lavaFlows {
            for dx in [-2,-1,1,2] {
                line(stream.map { ($0.0+dx,$0.1) },abs(dx) == 2 ? 0xe43932 : 0xff771d)
            }
            line(stream,0xffe357)
        }
        for x in [136,159,199] {
            glow(x,53,10,0xff7d20,90)
            for y in stride(from: 54, through: 68, by: 2) {
                let w = random(6)
                box(x-w,y,x+w,y,y<61 ? 0xff9645 : 0xe74959)
            }
        }
        // Pink surf over black volcanic sand.
        shape([(0,63),(36,69),(111,76),(162,74),(195,71),(219,66),
               (219,80),(0,80)],0xf499a5)
        shape([(0,64),(36,71),(111,77),(162,75),(195,73),(219,67),
               (219,80),(0,80)],0x321f44)
        for _ in 0..<42 { dot(random(220),77+random(3),0x86395d) }
        palm(15,12,dusk:true)
        planks(0x843448,0x5e2746,0xbd4c40,0x311e3b)
        nightLantern()
        // Wild hibiscus.
        for i in 0..<14 {
            let x = random(32), y = 60+random(28)
            shape([(1,100),(x-3,y+7),(x,y),(x+4,y+9)],i%2==0 ? 0x372443 : 0x583354)
            line([(1,99),(x,y)],0x8c4263)
        }
        for (x,y) in [(11,76),(20,83),(5,89)] {
            for (a,b) in [(0,-3),(3,0),(1,3),(-2,2),(-3,-1)] {
                oval(x+a,y+b,2,2,0xeb415f)
            }
            oval(x,y,2,2,0xff8436)
            line([(x,y),(x+4,y-4)],0xffdf55)
        }
    }

    private var lavaFlows: [[Dot]] {
        [[(162,22),(158,29),(151,32),(150,37),(141,44),(141,47),(136,53)],
         [(169,22),(166,29),(169,33),(163,38),(165,45),(159,53)],
         [(175,22),(177,29),(187,36),(186,42),(194,46),(199,53)]]
    }

    private func nightLantern() {
        let ink: RGB = 0x271936
        oval(187,96,21,3,0x381c3b)
        line([(181,74),(184,65),(188,63),(192,65),(196,74)],ink)
        shape([(177,75),(183,69),(193,69),(199,75),(196,92),(198,95),
               (178,95),(180,92)],ink)
        box(180,74,196,75,0xdb6c38)
        box(181,77,195,91,0xf58432)
        box(183,77,193,91,0xffbd40)
        oval(188,86,4,6,0xffe874)
        oval(188,87,2,4,0xfff9c6)
        line([(181,77),(195,91)],0x82362f)
        line([(195,77),(181,91)],0x82362f)
        box(180,93,196,93,0xf3954b)
        glow(188,85,25,0xff852e,103)
        glow(188,85,9,0xffec7c,85)
    }

    func calderaMotion(_ frame: Int) {
        for i in 0..<16 {
            let t = (frame+7*i)%15
            let sign = i%2 == 0 ? 1 : -1
            let x = 168 + sign*t*(1+i%3)/2
            let y = 21 - t*(15-t)/5 - i%3
            dot(x,y,t < 8 ? 0xfff795 : 0xff9231)
            if i%3 == 0 { dot(x,y+1,0xfc5332) }
        }
        for stream in lavaFlows {
            for i in 0..<3 {
                let step = (frame+8*i)%(4*(stream.count-1))
                let a = stream[step/4], b = stream[step/4+1]
                let x = a.0+(b.0-a.0)*(step%4)/4
                let y = a.1+(b.1-a.1)*(step%4)/4
                box(x-1,y,x+1,y,0xfffeb6)
            }
        }
        for i in 0..<8 {
            let x = [53,159,199][i%3]
            let w = abs(6-(frame+5*i)%13)
            box(x-w,55+2*i,x+w,55+2*i,0xffc05a)
        }
        star(188,84+frame%2,1,0xfffdb9)
    }
}
