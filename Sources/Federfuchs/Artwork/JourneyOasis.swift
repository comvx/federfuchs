extension Pixels {
    func journeyOasis() {
        let ink: RGB = 0x683442
        bands([(0,0x279fc8),(7,0x4bbacf),(14,0x6bd4d5),(20,0xa3e2ce),
               (26,0xd3edbc),(32,0xffefac),(37,0xffde8e),(44,0xffc16a)])
        glow(115,15,31,0xffdf69,157)
        oval(115,15,11,11,0xfffbad)
        oval(115,15,9,9,0xffffe0)
        for (x,y) in [(43,12),(68,9),(103,26),(128,23),(179,10),(209,23)] {
            box(x-11,y,x+12,y,0xfff5bf)
            box(x-7,y-1,x+5,y-1,0xfff9ce)
            box(x+10,y+2,x+16,y+2,0xfffcbe)
        }
        // The high plateau is still blue with the morning haze.
        shape([(0,38),(18,30),(31,34),(43,24),(58,30),(73,27),(89,34),
               (120,36),(154,29),(187,37),(219,31),(219,45),(0,45)],0xca9283)
        shape([(0,40),(48,31),(90,38),(127,33),(219,36),(219,52),(0,52)],0xf5b66e)
        for (x,y,h) in [(87,24,18),(198,24,19),(156,7,35)] {
            let w = h*6/5
            shape([(x-w,y+h),(x,y),(x+w,y+h)],0xa35047,0xb66a48)
            shape([(x-w,y+h),(x,y),(x+3,y+h)],0xf5a449)
            shape([(x-w,y+h),(x,y),(x-8,y+h)],0xffc65a)
            for i in stride(from: 3, to: h, by: 3) {
                let left = x-i*6/5
                let right = x+i*6/5
                box(left,y+i,x+1,y+i,0xe48740)
                box(x+2,y+i,right,y+i,0x8b4543)
                for j in stride(from: left+2, through:x, by: 6) {
                    box(j,y+i-1,j,y+i,0xe8933f)
                }
                dot(left,y+i-1,0xffe679)
            }
            shape([(x-4,y+4),(x,y),(x+4,y+4)],0xffea93)
            line([(x,y),(x+2,y+h)],0xd5783b)
        }
        // Wind-traced sand with a little camel caravan on the far shore.
        shape([(0,36),(29,40),(73,41),(122,44),(150,39),(169,41),
               (204,36),(219,37),(219,62),(0,62)],0xe98946)
        shape([(0,38),(46,53),(95,48),(138,44),(197,50),(219,45),
               (219,60),(0,60)],0xffdd75)
        shape([(0,48),(51,51),(107,49),(158,45),(202,48),(219,44),
               (219,58),(0,58)],0xffbc52)
        for i in 0..<73 {
            let x = random(217), y = 49+random(8)
            box(x,y,x+random(6),y,i%2==0 ? 0xf39043 : 0xffdf7e)
        }
        shape([(129,47),(143,40),(158,38),(169,40),(195,37),(205,40),(205,51),(129,51)],0xffbe57)
        for (x,y) in [(151,49),(170,49),(188,49)] {
            line([(x-3,y-4),(x-4,y),(x-2,y)],ink)
            line([(x+2,y-4),(x+3,y),(x+1,y)],ink)
            shape([(x-5,y-4),(x-5,y-6),(x-2,y-6),(x,y-9),(x+2,y-8),(x+4,y-6),
                   (x+6,y-10),(x+8,y-10),(x+9,y-9),(x+7,y-8),(x+5,y-4)],ink)
            dot(x+6,y-11,ink)
            line([(x-5,y-6),(x-7,y-4)],ink)
            box(x-1,y-6,x+2,y-5,0xc4323a)
            box(x-3,y+1,x+6,y+1,0xc8713d)
        }
        // The emerald pool reflects gold from the opposite bank.
        bands([(55,0x158f89),(58,0x12aaa3),(63,0x33cbbb),(69,0x81e6bd),
               (74,0xb5efa3),(79,0xffdf84)])
        for i in 0..<106 {
            let x = random(220), y = 56+random(21)
            box(x,y,x+random(7),y,i%4==0 ? 0x148d88 : 0x9ce8c2)
        }
        for (x,h) in [(27,18),(204,16),(216,21),(99,11)] {
            line([(x,56),(x-2,56-h/2),(x,56-h)],0x704037)
            line([(x+1,56),(x-1,56-h/2),(x+1,56-h)],0x8f562e)
            for (dx,dy) in [(-6,-5),(-9,0),(-7,5),(5,-6),(9,-2),(8,4)] {
                shape([(x,56-h),(x+dx/2,52-h+dy/2),(x+dx,56-h+dy),
                       (x+dx/2,55-h+dy/2)],0x297957)
            }
            oval(x,55,9,1,0x337f53)
        }
        for x in [17,28,39,180,194,207,218] {
            for _ in 0..<9 {
                let dx = random(22)-11, y = 58+random(16)
                shape([(x-2,81),(x+dx-1,y+5),(x+dx,y),(x+dx+2,y+7),(x+2,81)],0x287a53)
                line([(x,81),(x+dx,y)],0x9fc74a)
            }
        }
        palm(24,13,dusk:false)
        // Indigo rug edged with gold diamonds and woven stripes.
        bands([(80,ink),(81,0xffcc66),(82,0x91353d),(85,0xf49b3a),
               (86,0x256672),(87,0x26355c),(102,0xf8bf58),(103,0x6c2340)])
        for x in stride(from: -5,through:225,by:11) {
            shape([(x-5,95),(x,89),(x+5,95),(x,100)],0x99383a,0x44a693)
            shape([(x-2,95),(x,92),(x+2,95),(x,97)],0xfabc50)
            shape([(x-4,106),(x,103),(x+4,106),(x,109)],0xe47738)
            box(x-1,106,x+1,106,0xffcf6b)
        }
        oval(103,94,68,6,0x311f3c)
        // Shining brass teapot with a long curved spout and a turquoise jewel.
        oval(189,97,23,3,0x412039)
        oval(203,81,10,9,ink)
        oval(203,81,9,8,0xf69333)
        oval(203,81,7,6,ink)
        oval(203,81,6,5,0x4e6e4e)
        shape([(183,81),(173,80),(168,74),(161,73),(167,77),(172,85),(181,89)],0xffbc46,ink)
        shape([(179,96),(181,92),(175,89),(173,83),(177,78),(183,75),
               (196,75),(202,79),(204,86),(201,91),(196,93),(199,96)],0xc16433,ink)
        oval(188,84,13,8,0xf09b36)
        oval(186,82,10,6,0xffdb55)
        oval(182,80,4,2,0xfffdac)
        box(175,85,202,87,0x8e4139)
        box(175,85,202,85,0xfde86a)
        oval(190,86,4,4,ink)
        oval(190,86,3,3,0x048b91)
        box(189,84,190,85,0x8cf9de)
        box(180,94,197,95,0xffdb5c)
        shape([(178,76),(186,71),(192,71),(200,76)],0xffc949,ink)
        oval(189,69,2,3,ink)
        oval(189,69,1,2,0xffd74a)
        // Bowl of dates.
        oval(17,95,15,3,0x311f3c)
        shape([(3,85),(30,85),(25,94),(9,94)],0x23a6a0,ink)
        box(5,87,28,88,0xffcd56)
        for (x,y) in [(8,83),(15,82),(24,83),(12,79),(20,78)] {
            oval(x,y,4,3,ink)
            oval(x,y,3,2,0x9f4933)
            box(x-2,y-1,x,y-1,0xf49b47)
        }
    }

    func journeyOasisMotion(_ frame: Int) {
        birds(70,15,frame,0x71536a)
        for i in 0..<21 {
            let x = 46 + i*61%128
            let y = 57 + i*7%17
            let width = abs(8-(frame+5*i)%17)/2
            box(x-width,y,x+width,y,0xfbffc0)
        }
        for (x,y,t) in [(182,81,0),(26,86,13),(190,69,21)] {
            let phase = (frame+t)%28
            if phase<5 { star(x,y,phase==2 ? 1 : 0,0xfffada) }
        }
    }
}
