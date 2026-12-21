import Foundation

extension Pixels {
    func polarFjord() {
        // A broad curtain of northern lights folds over a second, more
        // distant violet band. Reflections are calculated before snowfall.
        bands([(0,0x0d1037),(9,0x141746),(19,0x1a2256),(28,0x25316a),
               (36,0x364886),(43,0x5b70a2),(48,0x9b8ec1)])
        for x in 0...219 {
            let u = Double(x)
            let violet = Int(25 + 9*sin(u*0.093+1.2) + 5*sin(u*0.031))
            let jade = Int(21 + 9*sin(u*0.056) + 4*sin(u*0.106))
            curtain(x,violet,0xa442ed,0xffadf9,120+random(34))
            curtain(x,jade,0x0ed995,0x83fee8,176+random(58))
        }
        for _ in 0..<144 {
            let x = random(220), y = random(44)
            dot(x,y,random(3) == 0 ? 0xffffff : 0xb0cce9)
        }
        for (x,y) in [(79,13),(122,26),(149,8),(200,24),(49,28)] {
            star(x,y,1,0xffffff)
            glow(x,y,6,0xb5e9ff,65)
        }
        glow(182,15,22,0xa5eaff,82)
        oval(182,15,8,8,0xf6ffea)
        oval(185,13,7,7,0x223b6e)
        let sky = buffer
        // Ice, distant jagged silhouettes and dark spruce islands.
        for x in stride(from: -3, to: 222, by: 16) {
            let y = 41+random(7)-abs(x-155)/8
            shape([(x-20,53),(x,y),(x+19,53)],0x4a5591)
            shape([(x-14,48),(x,y),(x+9,48),(x+2,y+4),(x-2,y+7),(x-3,y+5)],0xa2b9de)
        }
        shape([(0,31),(22,39),(37,33),(58,40),(80,41),(103,46),(118,46),
               (143,52),(165,51),(183,48),(197,40),(219,36),(219,55),(0,55)],0x212959)
        for x in stride(from: 1, through: 219, by: 3) where x<134 || x>180 {
            let h = 7+random(8)
            shape([(x-3,53),(x,53-h),(x+3,53)],0x142042)
        }
        box(0,53,219,54,0x5e8eae)
        // Small warm windows across the fjord.
        for x in [114,125,174,184] {
            box(x-4,47,x+4,53,0x351f42)
            shape([(x-6,48),(x,43),(x+6,48)],0x87badb)
            box(x-2,49,x-1,51,0xffaf4d)
            box(x+1,49,x+2,51,0xffef85)
            glow(x,50,9,0xffac59,72)
        }
        reflectWater(54,to:86,tint:0x122d63,depth:50)
        // A foreshortened reflection of the aurora further down the water.
        for y in 59...81 {
            let offset = random(11)-5
            let row = (81-y)*2
            for x in 0...219 {
                let a = (220+x+offset)%220
                let value = sky[220*row+a]
                let i = 220*y+x
                buffer[i] = blend(buffer[i],value,165)
            }
        }
        for _ in 0..<78 {
            let x = random(220), y = 55+random(24)
            box(x,y,x+random(10),y,random(4)==0 ? 0x73bfe0 : 0x233767)
        }
        for (x,y,h) in [(1,70,75),(28,74,37),(14,76,61),(211,69,54),(219,63,78)] {
            spruce(x,y,h)
        }
        for (x,y,w) in [(0,75,36),(24,79,39),(221,72,28),(205,80,46)] {
            oval(x,y+3,w,8,0x7caad4)
            oval(x,y,w,8,0xc8e2ed)
            oval(x-2,y-2,w-4,7,0xeaf8ff)
        }
        planks(0x5f5676,0x3b345a,0x9381a1,0x202241)
        // Drifts across the timber pier.
        for x in stride(from: 0, through: 224, by: 9) {
            let y = 107 + random(6)
            oval(x,y+2,9,6,0x8bb5d8)
            oval(x,y,9,5,0xd8f1ff)
            if x < 48 || x > 150 {
                oval(x,82,8,3,0x8bb5d8)
                oval(x,81,8,2,0xd8f1ff)
            }
        }
        snowSled()
        snowLight()
        winterCup()
    }

    private func curtain(_ x: Int, _ y: Int, _ hue: RGB, _ light: RGB, _ power: Int) {
        for i in -23...6 {
            let row = y+i
            if row < 0 { continue }
            let index = row*220+x
            let c = i >= -2 ? blend(hue,light,148) : hue
            let fade = i < 0 ? 23+i : max(0,23-4*i)
            buffer[index] = blend(buffer[index],c,power*fade/23)
        }
    }

    private func spruce(_ x: Int, _ y: Int, _ h: Int) {
        box(x-2,y-h,x+2,y,0x160f35)
        for n in 1...5 {
            let w = (n+1)*h/30, b = y-h+n*h/6
            shape([(x-w,b),(x,b-h/4),(x+w,b),(x,b+1)],0x121638)
            shape([(x-w,b),(x,b-h/4),(x+w,b),(x+2,b-4),(x,b-2),(x-1,b-4)],0x496d9b)
            line([(x-w,b-1),(x,b-h/4),(x+w/2,b-h/9)],0xb9e0f6)
            line([(x-w,b-2),(x,b-h/4-1),(x+w/2,b-h/9-1)],0xe4f8ff)
        }
    }

    private func snowSled() {
        let ink: RGB = 0x371f39
        // A drift curls up around the runners at the end of the pier.
        oval(208,96,50,13,0x99bdde)
        oval(202,93,45,10,0xd8efff)
        oval(216,89,45,7,0xf5fcff)
        oval(189,101,32,4,0x759dc6)
        oval(190,100,24,2,0x3a4566)

        // Two steam-bent wooden runners. Offset the back pair of uprights
        // and the rear runner to show depth under the snow-covered seat.
        for (x,y) in [(4,-5),(0,0)] {
            let wood: RGB = x == 0 ? 0xd06a2c : 0x853c33
            let honey: RGB = x == 0 ? 0xffbe5c : 0xc96c3b
            for foot in [177,203] {
                box(foot+x,85+y,foot+x+4,97+y,ink)
                box(foot+x+1,85+y,foot+x+3,97+y,wood)
                box(foot+x+1,87+y,foot+x+1,96+y,honey)
            }
            let curve = [(168,84),(166,82),(162,82),(160,85),(160,90),
                         (163,95),(169,98),(175,99),(212,99)]
            for (width,color) in [(2,ink),(1,wood)] {
                for dx in -width...width {
                    for dy in -width...width {
                        line(curve.map { ($0.0+x+dx,$0.1+y+dy) },color)
                    }
                }
            }
            line(curve.map { ($0.0+x+1,$0.1+y-1) },honey)
            box(173+x,101+y,212+x,101+y,0x354560)
        }
        // Beech slats and brass rivets.
        box(170,79,214,86,ink)
        box(171,80,213,84,0xbd4d27)
        box(171,81,213,82,0xffaf47)
        for a in [179,205] {
            box(a-1,82,a+1,84,ink)
            dot(a,83,0xffdf7d)
        }
        // Piled powder hangs over the front of the seat.
        box(169,76,215,80,0x93b5da)
        for (x,y,w,h) in [(170,77,5,3),(178,75,7,6),(185,75,6,4),(194,77,7,3),(210,76,6,4)] {
            oval(x,y+1,w,h,0xb0d1ec)
            oval(x,y-1,w,h,0xf5fcff)
        }
        oval(174,79,3,3,0xeef9ff)
        oval(188,78,2,3,0xeef9ff)
        oval(216,100,7,4,0xdcf5ff)
        oval(170,102,5,2,0xecfbff)
        for x in [159,162,187,204,218] {
            box(x,104,x+2,104,0xf8ffff)
        }
    }

    private func snowLight() {
        let dark: RGB = 0x291632
        line([(196,55),(197,49),(201,46),(205,49),(206,55)],dark)
        box(190,74,212,78,dark)
        box(192,75,210,76,0xa64b30)
        box(191,57,211,73,dark)
        box(193,58,209,73,0x9b3a2c)
        box(194,59,208,73,0xff8e1b)
        box(196,59,206,73,0xffc443)
        oval(201,69,4,4,0xffffb7)
        shape([(199,69),(201,62),(204,69)],0xfff6bc)
        line([(194,59),(208,73)],0x6d2923)
        line([(194,73),(208,59)],0x6d2923)
        shape([(189,58),(198,52),(204,52),(213,58)],0x992d27,dark)
        line([(190,57),(198,51),(204,51),(212,57)],0xffb23a)
        box(195,50,207,53,dark)
        oval(201,50,6,1,0xff9f3c)
        glow(201,67,29,0xff8532,96)
        glow(201,67,14,0xffcf45,110)
    }

    private func winterCup() {
        oval(19,96,16,3,0x252148)
        oval(7,85,6,6,0x201631)
        oval(7,85,4,4,0xe24f42)
        oval(7,85,2,2,0x36285d)
        shape([(9,77),(30,77),(29,91),(24,95),(14,95),(10,91)],0xb52e38,0x241732)
        box(12,80,25,91,0xe24d38)
        star(19,86,3,0xffecb3)
        line([(17,84),(21,88)],0xffecb3)
        line([(17,88),(21,84)],0xffecb3)
        oval(19,77,10,2,0xffefe6)
        oval(19,77,8,1,0x803c36)
        box(14,76,16,77,0xfff0d5)
        box(19,75,21,77,0xfff0d5)
    }

    func fjordMotion(_ frame: Int) {
        // Light travels along the curved edge of the luminous curtain.
        for i in 0..<3 {
            let x = 25+(frame*2+i*67)%170
            if x > 166 && x < 194 { continue }
            let u = Double(x)
            let y = Int(21 + 9*sin(u*0.056) + 4*sin(u*0.106))
            glow(x,y-2,7,0xa6fff3,42)
        }
        for i in 0..<86 {
            let x = (i*97+frame/3+abs(frame%8-4))%220
            let y = (i*43+frame*(1+i%2))%106
            dot(x,y,0xeeffff)
            if i%7 == 0 {
                dot(x+1,y,0xc4e6ff)
                dot(x,y+1,0xb2ddf5)
            }
        }
        for (i, p) in [(5,69),(27,73),(175,71),(158,102),(214,95),(39,106)].enumerated() {
            let t = (frame+i*4)%19
            if t < 5 {
                star(p.0,p.1,t == 2 ? 2 : 1,0xffffff)
                glow(p.0,p.1,5,0xbdf8ff,66)
            }
        }
        for i in 0..<5 {
            let t = (frame+4*i)%19
            let x = 148+i*8
            if t<8 { box(x-t,57+i*2,x+t,57+i*2,0x53bec5) }
        }
        for i in 0..<9 {
            dot(17+abs(5-(frame+i)%10),73-i,0xe2f2ff)
        }
        star(201,66+frame%2,1,0xffffd5)
    }
}
