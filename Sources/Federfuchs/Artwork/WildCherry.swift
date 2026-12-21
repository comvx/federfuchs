extension Pixels {
    func cherryGarden() {
        bands([(0,0x8f99e1),(9,0xcbaeea),(17,0xffc8dc),(27,0xffdbc5),
               (37,0xffedc5),(48,0xf8d2cc)])
        glow(128,18,29,0xffe49f,136)
        oval(128,18,12,12,0xfff6d0)
        for (x,y) in [(63,13),(90,20),(127,25),(145,16),(195,7)] {
            box(x-14,y,x+10,y,0xfffee1)
            box(x-9,y-1,x+2,y-1,0xfffee1)
        }
        shape([(0,38),(56,22),(76,31),(89,26),(112,35),(133,32),(148,37),
               (172,25),(181,26),(198,21),(219,20),(219,55),(0,55)],0xd294b3)
        shape([(0,33),(33,42),(53,34),(84,45),(112,37),(130,44),(165,33),
               (177,39),(219,24),(219,56),(0,56)],0x956f9b)
        for x in stride(from: 0, to: 220, by: 11) {
            crown(x,48+random(7),9,0x304757,0x587c78,0x92a569)
        }
        // Vermilion torii gate, dark swept cap and crossbeam.
        let ink: RGB = 0x392039
        for x in [152,182] {
            box(x,18,x+5,54,ink)
            box(x+1,19,x+4,54,0xd23035)
            box(x+1,20,x+1,54,0xff8150)
        }
        box(145,26,194,28,0x7a2947)
        box(145,26,194,27,0xe84134)
        box(167,19,172,28,0x9f2740)
        box(168,21,171,25,0xffb449)
        shape([(139,12),(151,15),(188,15),(200,12),(195,20),(144,20)],0xd32c36,ink)
        shape([(138,10),(149,13),(190,13),(201,10),(198,14),(190,16),(149,16),(141,14)],ink)
        box(145,18,194,18,0xff7841)
        // Bridge. Draw the deck and both rails on the same parabola.
        for x in 111...219 {
            let y = 44 + (x-169)*(x-169)/165
            box(x,y,x,y+5,ink)
            box(x,y,x,y+2,0xe1543e)
            box(x,y-9,x,y-8,ink)
            box(x,y-7,x,y-7,0xff794b)
            dot(x,y-4,0xbb2d37)
            if x%9 == 0 {
                box(x-1,y-10,x+1,y,0x992437)
                box(x-1,y-11,x+1,y-10,ink)
                box(x,y-10,x,y-1,0xff7b53)
                dot(x,y-11,0xffd780)
            }
        }
        box(0,58,219,59,0x534462)
        reflectWater(59,to:83,tint:0x6abdc5,depth:151)
        for _ in 0..<53 {
            let x = random(220), y = 60+random(20)
            box(x,y,x+random(8),y,random(3) == 1 ? 0xffdbc6 : 0x97e3da)
        }
        // Koi by the steps.
        oval(180,69,6,2,0xfff4d0)
        shape([(184,69),(190,66),(190,72)],0xff7d42)
        box(177,68,179,70,0xed5342)
        dot(175,69,ink)
        // Trunks and blossoms frame the view without obscuring the gate.
        shape([(0,78),(9,61),(16,40),(9,27),(0,22),(0,12),(13,20),(21,31),
               (27,26),(22,8),(27,1),(31,24),(48,16),(61,1),(79,0),(54,21),
               (32,33),(23,49),(20,70),(29,79)],0x532f49)
        shape([(7,73),(17,50),(18,39),(25,30),(22,42),(18,61)],0x885065)
        line([(10,54),(17,41),(13,28)],0xaf6870)
        shape([(219,18),(209,22),(200,42),(208,60),(219,68)],0x663249)
        line([(202,38),(205,49),(218,60)],0xb1595c)
        for (x,y,r) in [(0,32,15),(13,10,20),(30,3,18),(46,17,11),
                        (64,0,14),(76,5,8),(214,12,13),(219,27,12),(199,0,13)] {
            crown(x,y,r,0xb43a71,0xf0759e,0xffb8c9)
            for _ in 0..<r {
                let a = x+random(r*2)-r, b = y+random(r)-r/2
                box(a,b,a+2,b,0xffcad6)
                dot(a+1,b-1,0xfff0e1)
                dot(a+1,b+1,0xffdee3)
            }
        }
        for (x,y,r) in [(0,62,12),(24,74,14),(40,80,8),(209,64,12),(220,70,12)] {
            crown(x,y,r,0x284253,0x407562,0x91ac63)
        }
        planks(0xc36653,0x913f49,0xeb9573,0x662840)
        teaTray()
        gardenLamp()
        for _ in 0..<30 {
            let x = random(220), y = 89+random(20)
            box(x,y,x+2,y,0xff9bbe)
            dot(x+1,y-1,0xffdae1)
        }
    }

    private func gardenLamp() {
        let shade: RGB = 0x493447
        oval(20,92,17,3,0x773944)
        box(17,62,23,88,shade)
        box(18,66,20,85,0x9b7774)
        shape([(9,92),(10,87),(16,83),(24,83),(30,87),(31,92)],0x745869,shade)
        box(9,68,31,71,shade)
        box(10,68,30,69,0xb29786)
        box(12,53,28,67,shade)
        box(14,55,26,66,0xffb455)
        box(16,56,24,65,0xfff097)
        box(19,55,20,66,shade)
        box(14,60,26,61,shade)
        shape([(4,54),(12,49),(20,41),(27,49),(36,54)],0x735471,shade)
        line([(5,53),(12,48),(20,41),(28,48),(35,52)],0xffb6cb)
        box(5,54,35,55,shade)
        oval(20,42,3,3,shade)
        glow(20,60,17,0xffc35a,110)
    }

    private func teaTray() {
        let ink: RGB = 0x48263e
        oval(189,94,26,5,ink)
        oval(189,93,24,4,0x91283c)
        oval(207,84,6,6,ink)
        oval(207,84,4,4,0xd7d2ba)
        oval(207,84,3,3,0xd77460)
        shape([(191,85),(180,78),(176,78),(182,88),(190,91)],0xe7d7be,ink)
        oval(194,85,11,9,ink)
        oval(194,85,10,8,0x93b4b0)
        oval(193,84,8,6,0xffefce)
        oval(194,78,7,2,ink)
        oval(194,77,6,1,0xffefce)
        box(193,74,195,76,ink)
        oval(193,85,3,2,0xe6607b)
        box(172,93,178,95,ink)
        shape([(168,86),(182,86),(179,93),(171,93)],0xffebd3,ink)
        box(169,86,181,87,0x91aa55)
    }

    func cherryMotion(_ frame: Int) {
        for i in 0..<27 {
            let t = (frame+19*i)%83
            let x = ((i*59+t/2+abs(6-t%12)/2)%220)
            let y = t
            let c: RGB = i%3 == 0 ? 0xff5080 : 0xffa9d3
            box(x,y,x+1,y,c)
            dot(x+t/3%2,y+1,0xffebef)
        }
        let w = frame%9
        box(167-w,72,167+w,72,0xc7fff4)
        box(199-w/2,76,199+w/2,76,0xc7fff4)
    }
}
