extension Pixels {
    func coralGarden() {
        bands([(0,0x75e9dc),(4,0x39cec9),(10,0x21b8bc),(17,0x14a2b2),(24,0x1290ac),
               (33,0x117da6),(44,0x15649a),(57,0x1d5085),(68,0x1a3e79),(76,0x143266)])
        for (x,w) in [(12,9),(31,4),(35,15),(81,6),(122,13),(152,7),(171,18),(194,6),(218,11)] {
            for y in 0..<74 {
                let a = x-y/2
                for i in a...a+w+y/6 where (0..<220).contains(i) {
                    dot(i,y,blend(buffer[i+220*y],0xa5fff7,80-y))
                }
            }
        }
        for _ in 0..<105 {
            let x = random(220), y = random(6)
            box(x,y,x+random(10),y,0xaaffdf)
        }
        for _ in 0..<150 { dot(random(220),random(78),0x5bc8d1) }
        // Sunken colonnade.
        for x in [19,43,67,91,115,139,163,187] {
            let y = 48+abs(126-x)/9
            oval(x,y,15,17,0x164e79)
            oval(x,y+3,10,14,0x226894)
            box(x-10,y+3,x+10,75,0x226894)
            box(x+9,y-4,x+14,77,0x164e79)
            box(x+7,y-7,x+16,y-4,0x195a83)
        }
        for x in stride(from: -4,to: 235,by: 12) {
            let y = 66+random(12)
            oval(x,y,12,11,0x143063)
            oval(x,y,10,7,0x19477c)
            for _ in 0..<7 {
                let r = random(5)+2
                let a = x+random(13)-6, b = y+random(8)
                oval(a,b,r,r,0x0e3b68)
                oval(a,b-1,r-1,r-1,0x205b7e)
                dot(a,b-r,0x3899a1)
            }
        }
        for (x,h) in [(2,52),(9,37),(38,25),(49,31),(182,32),(192,28),(210,34),(217,55)] {
            for i in 0..<h {
                let a = x + abs(i%16-8)/2
                let w = i < h-6 ? 2 : 1
                box(a-w,80-i,a+w,80-i,0x0c4664)
                box(a-w,79-i,a,79-i,0x19b6a3)
                dot(a-w,79-i,0xa5ee91)
            }
        }
        for (x,y) in [(9,79),(32,80),(175,82),(215,82)] {
            for i in 0..<3 {
                let a = x+i*4, b = y-7-random(11)
                box(a,b,a+4,y,0x67275c)
                box(a,b,a+2,y,0xd25d91)
                oval(a+2,b,3,2,0xffb279)
                oval(a+2,b,2,1,0x90264c)
                dot(a+1,b+3,0xffb690)
            }
        }
        for (x,y,violet) in [(12,85,false),(40,88,true),(178,83,false),(209,80,true),(199,90,false)] {
            let path = [(0,0),(0,-16),(-5,-21),(-5,-31),(0,-16),(6,-20),(6,-26),(6,-20),
                        (11,-23),(11,-30),(11,-23),(6,-20),(0,-16),(0,-9),(-11,-14),(-11,-23)]
            for r in (0...2).reversed() {
                let colors: [RGB] = violet ? [0xffb4ed,0xc854b4,0x4c286a] : [0xffb565,0xf54a60,0x832353]
                for i in -r...r {
                    line(path.map { (x+$0.0+i,y+$0.1+r) },colors[r])
                }
            }
        }
        // Sandstone shelf dotted with colourful sea glass.
        box(0,81,219,110,0x144b6e)
        box(0,83,219,110,0x9c688a)
        box(0,83,219,102,0xf4b270)
        box(0,83,219,95,0xffd995)
        box(0,83,219,84,0xffefc2)
        for _ in 0..<191 {
            let x = random(220), y = random(24)+84
            let choices: [RGB] = [0xe69a69,0xffe398,0xffedc3,0xbd7170]
            box(x,y,x+random(4),y,choices[random(4)])
        }
        for (x,y,r) in [(0,105,6),(9,106,4),(30,105,6),(214,103,8),(195,105,6),(157,108,4)] {
            oval(x,y,r,r-1,0x4b558c)
            oval(x,y-1,r-1,r-2,0x36b2bc)
            box(x-2,y-r+2,x,y-r+2,0xb9f7dc)
        }
        oval(98,94,71,6,0xca846b)
        oval(100,94,60,4,0x955179)
        // Open scallop shell cradling a pearl.
        oval(190,96,17,3,0xc97a67)
        for i in -2...2 {
            let x = 190+i*5, y = 76+i*i
            oval(x,y,5,7,0x812e68)
            oval(x,y,4,6,0xffc1bd)
            shape([(x-4,y),(x+4,y),(192+i*2,90),(188+i*2,90)],0xd65a91)
            line([(x,y-5),(190+i,90)],0xff9bb4)
        }
        oval(190,90,16,7,0x772451)
        oval(190,89,15,6,0xf689a3)
        oval(190,87,15,4,0xffc4c6)
        oval(190,87,12,3,0x813365)
        glow(190,83,15,0xb6ffff,124)
        oval(190,84,6,6,0x9462ac)
        oval(190,83,5,5,0xc6dafa)
        oval(189,82,4,4,0xfff8e7)
        box(186,80,188,82,0xffffff)
        for d in [2,0] {
            shape([(6,91+d),(14,89+d),(16,81+d),(20,88+d),(29,88+d),
                   (22,93+d),(25,100+d),(17,96+d),(11,101+d),(13,94+d)],
                  d == 0 ? 0xff6a47 : 0xb95462)
        }
        for (x,y) in [(17,86),(12,91),(18,92),(21,96),(23,90),(14,96)] { dot(x,y,0xffeb8c) }
    }

    func reefCurrent(_ t: Int) {
        for i in 0..<18 {
            let y = 72-(i*37+t)%72
            let x = (i*39+9)%215 + abs((t+i*3)%16-8)/2
            if i%3 == 0 {
                oval(x,y,2,2,0x74dfef)
                oval(x,y,1,1,0x207eaf)
                dot(x-1,y-1,0xffffff)
            } else { dot(x,y,0xb8fff6) }
        }
        for i in 0..<8 {
            let x = (t/2+i*11)%240-10
            let y = 21+i*7%15
            oval(x,y,2,1,0x136489)
            line([(x-2,y),(x-4,y-1),(x-4,y+1)],0x136489)
        }
        for (x,y,s,orange) in [(26,29,1,true),(172,21,-1,false),(196,40,-1,true)] {
            let a = x+s*(abs((t+x)%48-24)/2-6)
            let b = y+abs((t+y)%16-8)/2
            let tail = a-s*(t%4 < 2 ? 13 : 11)
            let body: RGB = orange ? 0xff732b : 0xffcf34
            shape([(a-s*6,b),(tail,b-4),(tail,b+4)],body,0x50264d)
            oval(a,b,9,6,0x432750)
            oval(a,b,8,5,body)
            oval(a,b-3,6,2,0xffb132)
            for offset in [-4,2] {
                let q = a+s*offset
                let h = offset < 0 ? 4 : 5
                box(q-1,b-h,q+1,b+h,orange ? 0xfff5db : 0x222751)
            }
            oval(a+s*5,b-1,1,1,0x201c40)
            dot(a+s*5,b-2,0xffffff)
            line([(a,b+1),(a-4*s,b+2),(a-3*s,b+4)],0xef5641)
        }
        fairySpark(188,81,t,0xf0fffe)
    }
}
