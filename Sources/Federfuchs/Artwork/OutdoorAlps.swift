extension Pixels {
    func summit() {
        bands([(0,0x378cd3),(8,0x49ade9),(17,0x73c5f3),(23,0x95d6f8),
               (32,0xbce3ed),(39,0xe0f5f8)])
        glow(78,12,32,0xffef9c,99)
        oval(78,12,8,8,0xffefaa)
        oval(78,12,7,7,0xfffee7)
        for (x,y) in [(1,22),(89,26),(132,36),(213,25)] {
            cumulus(x,y,0xffffed,0xc2e7f5)
        }
        for (x,y) in [(18,10),(61,9),(81,16),(128,6),(183,16),(209,11)] {
            box(x-9,y,x+12,y,0xdcf4ff)
            box(x-4,y-1,x+5,y-1,0xf7ffff)
        }
        // A distant ice field behind the nearest rock faces.
        for x in stride(from: -6, through: 220, by: 13) {
            let y = 15+random(25)
            shape([(x-23,51),(x,y),(x+28,51)],0x96bbd9)
            shape([(x-6,y+8),(x,y),(x+6,y+8),(x+1,y+6),(x-2,y+9)],0xfffef3)
        }
        peak(40,11)
        peak(194,19)
        peak(156,4)
        shape([(0,44),(16,47),(43,42),(48,48),(67,47),(111,60),(130,55),
               (166,49),(193,42),(219,47),(219,78),(0,78)],0x568ca0)
        for x in stride(from: 0, through: 219, by: 3) {
            let y = 54-abs(x-100)/12+random(5)
            pine(x,y,5+random(9),0x376f77,0x4d8990)
        }
        box(0,55,219,80,0x408478)
        shape([(0,56),(37,55),(83,65),(145,61),(174,56),(200,51),
               (219,54),(219,80),(0,80)],0x91b749)
        shape([(0,59),(67,69),(120,66),(186,60),(219,54),(219,80),(0,80)],0xb7cf4b)
        shape([(0,66),(21,63),(118,76),(193,69),(219,65),(219,80),(0,80)],0x6eaa43)
        // A footpath winds up to a timber chalet.
        shape([(181,59),(186,59),(171,64),(190,70),(169,80),(150,80),
               (181,70),(166,64)],0xffdd8e)
        box(177,48,193,58,0x57313a)
        box(178,49,192,57,0xa05132)
        box(189,43,191,49,0x623444)
        shape([(173,51),(184,42),(197,51)],0xd44432,0x5a2935)
        line([(173,50),(184,41),(197,50)],0xff9a48)
        box(183,52,186,58,0x462437)
        for x in [179,189] { box(x,52,x+2,54,0xffe58e) }
        for (x,y,h) in [(3,70,54),(15,73,36),(27,67,30),(205,62,30),(212,68,48),(218,75,39)] {
            pine(x,y,h,0x174751,0x267454)
        }
        for _ in 0..<130 {
            let x = random(220), y = 66+random(14)
            box(x,y,x+1,y,0x478448)
            if x < 153 || x > 190 { dot(x,y-1,random(2) == 0 ? 0xfff69c : 0xff7f65) }
        }
        for x in [3,9,10,16,23,196,200,210,215,218] {
            let y = 66+random(11)
            line([(x-2,80),(x,y)],0x28613d)
            oval(x,y,2,1,0xfffdea)
            box(x,y-2,x,y+2,0xfffdea)
            dot(x,y,0xffae33)
        }
        picnic()
    }

    private func peak(_ x: Int, _ y: Int) {
        func facet(_ points: [Dot], _ color: RGB) {
            shape(points.map { ($0.0+x,$0.1+y) },color)
        }
        facet([(-43,42),(-28,26),(-22,24),(-17,15),(-12,14),(-4,4),(0,0),
               (8,10),(12,13),(18,23),(27,27),(40,44)],0x386387)
        facet([(-42,42),(-27,26),(-18,23),(-8,10),(0,0),(-2,14),(-9,23),
               (-16,36),(-23,34),(-28,40)],0x6c9fbd)
        facet([(0,0),(6,9),(10,12),(16,23),(8,17),(11,26),(5,19),(2,21),
               (-1,13),(-4,17),(-3,8)],0xaccfea)
        facet([(-27,27),(-17,15),(-13,14),(-8,9),(-3,3),(0,0),(-1,7),
               (2,13),(-3,10),(-8,22),(-8,16),(-14,22),(-13,17),(-17,18),
               (-21,26),(-20,22)],0xfffff3)
        facet([(-13,32),(-4,19),(-8,29),(-8,25)],0xebf3e9)
        facet([(15,23),(25,28),(31,35),(19,30),(19,32)],0xa4c7df)
        facet([(1,24),(6,29),(8,36)],0x73a9ca)
    }

    private func pine(_ x: Int, _ y: Int, _ h: Int, _ shade: RGB, _ light: RGB) {
        box(x-1,y-h,x+1,y,0x3f3933)
        for level in 1...4 {
            let w = max(1, h*(level+2)/27), b = y-h+level*h/5
            shape([(x-w,b),(x,b-h/3),(x+w,b),(x+2,b-2),(x,b+1),(x-2,b-2)],shade)
            shape([(x-w,b),(x,b-h/3),(x-w/3,b-1)],light)
        }
    }

    private func picnic() {
        planks(0xaa6741,0x7f4935,0xd58a46,0x60313c)
        // A red gingham picnic blanket wraps over the edge of the table.
        for y in 81...110 {
            for x in 28...169 {
                let fold = min(y,106)
                let check = ((x+fold/3)/6)%2 + ((y-81)/4)%2
                let cloth: [RGB] = [0xba3c38,0xf29874,0xffedb6]
                let shade = y<=106 ? 0 : 90
                let tint = y>90 && y<100 && x>32 && x<164 ? 85 : 0
                dot(x,y,blend(cloth[check],0x512036,shade+tint))
            }
        }
        let ink: RGB = 0x392536
        // A thermos of hot tea with a small enamel cup.
        oval(188,95,23,4,0x783636)
        box(187,64,201,93,ink)
        box(188,65,200,92,0x226956)
        box(188,65,191,90,0x3b9b71)
        box(192,65,192,91,0x82c870)
        box(188,69,200,71,0xbcdfe5)
        box(188,89,200,91,0xbcdfe5)
        box(187,60,201,68,ink)
        box(188,61,200,67,0x394b50)
        box(190,61,192,67,0x909993)
        shape([(190,81),(194,75),(198,81)],0xfadc86)
        oval(167,89,4,4,ink)
        oval(167,89,2,2,0xaf6946)
        box(168,83,182,95,ink)
        box(169,84,181,94,0xe33b2d)
        box(170,84,172,94,0xff8d4e)
        box(169,84,181,85,0xffe7ac)
        // A folded trail map and compass lie on the left.
        shape([(4,85),(13,88),(21,84),(31,87),(34,101),(23,98),(16,102),
               (6,99)],0xffecae,0x784830)
        shape([(14,89),(20,85),(23,97),(17,101)],0xd8c286)
        line([(7,89),(13,93),(20,91),(27,95)],0x629960)
        oval(27,97,7,7,ink)
        oval(27,97,6,6,0xffba54)
        oval(27,97,5,5,0xfff5c8)
        shape([(30,93),(28,98),(25,97)],0xdf493f)
        line([(27,97),(24,100)],0x415b5b)
    }

    func summitMotion(_ frame: Int) {
        birds(113,17,frame,0x345477)
        for i in 0..<8 {
            let x = 173 + (i+frame)%4
            dot(x,80-i,0xfffdca)
        }
        for i in 0..<2 {
            let t = (frame+12*i)%27
            let a = 30+i*165 + abs(t-13), b = 57 + (t%6-3)*(t%6-3)/2
            let r = frame%2+1
            oval(a-r,b-1,r,1,0xffad35)
            oval(a+r,b-1,r,1,0xffe15b)
            box(a,b-1,a,b+1,0x673532)
        }
    }
}
