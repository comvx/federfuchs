import Foundation

extension Pixels {
    func orbit() {
        // A quantized cloud field makes a diagonal Milky Way behind the stars.
        let colors: [RGB] = [0x120f35,0x1c174c,0x2d1c6a,0x452588,0x6a329f,
                             0x9544bf,0xbf55c8,0xf582cf,0xffb1d7]
        for y in 0..<80 {
            for x in 0..<220 {
                let u = Double(x), v = Double(y)
                let center = 58 - u*0.39 + 6*sin(u*0.05)
                let cloud = sin(u*0.13+v*0.16) + cos(v*0.33-u*0.07)
                let dust = 0.5*sin(u*0.46+v*0.81) + Double(random(6))*0.13
                let level = Int(6.1 + cloud + dust - abs(center-v)*0.24)
                dot(x,y,colors[min(8,max(0,level))])
            }
        }
        glow(8,0,59,0x2c87c6,135)
        for _ in 0..<294 {
            let c: [RGB] = [0x7168ce,0xebb7ff,0xf6ffef,0x89edff,0xffcb76]
            dot(random(220),random(78),c[random(5)])
        }
        for (x,y) in [(25,10),(102,8),(58,35),(199,50),(120,31),(7,44),(208,6)] {
            glow(x,y,7,0x99ebff,136)
            star(x,y,1,0xffffff)
        }
        glow(33,28,25,0x6a66ff,97)
        oval(33,28,10,10,0x74efff)
        oval(34,29,9,9,0x4289d4)
        oval(36,30,7,7,0x4f42a4)
        oval(36,28,2,2,0x3a3388)
        oval(39,33,1,1,0x3a3388)
        glow(170,30,44,0xe16eff,92)
        ring(front:false)
        // The sunlit limb and layers of rolling clouds of a gas giant.
        let gas: [RGB] = [0xffa356,0xffdb72,0xffcb63,0xfc8354,0xe85d64,0xffa448,
                          0xffcf6b,0xfff2ba,0xffab50,0xff775a,0xdd496b,0xffcc80]
        for j in -23...23 {
            for i in -23...23 where i*i+j*j <= 23*23 {
                let d = i*i+j*j
                let band = (j*3+i)/12 + 6
                let base = gas[max(0,min(11,band))]
                let shade = min(214,max(0,(i*2+j)*4))
                var color = blend(base,0x4a1c78,shade)
                if d > 420 && i+j < -12 { color = blend(color,0xfff4a1,169) }
                dot(170+i,30+j,color)
            }
        }
        ring(front:true)
        // The close planet curves under the astronaut's workbench.
        for x in 0..<220 {
            let y = 60+(x-86)*(x-86)/650
            box(x,y,x,79,0x2970ce)
            box(x,y,x,y+4,0x4bcbef)
            box(x,y,x,y+1,0xbffff2)
            dot(x,y,0xffffff)
        }
        for _ in 0..<80 {
            let x = random(192)
            let y = 66+(x-86)*(x-86)/650 + random(16)
            box(x,y,x+random(15),y,0x72d7ff)
        }
        // Riveted flight deck, status lights and keyboard.
        let ink: RGB = 0x21163e
        bands([(78,ink),(80,0xbebffa),(82,0x615f99),(100,0x434578),
               (103,0x9ba6ed),(105,ink),(107,0x333168)])
        for x in [7,49,91,133,175,217] {
            line([(x,82),(x-10,101)],0x37365e)
            line([(x+1,82),(x-9,101)],0x8c84bd)
            for y in [83,99] { box(x+3,y,x+4,y+1,0xc2d5ff) }
            box(x,107,x+22,109,0x4bdcf7)
            box(x,108,x+22,108,0xf3ffff)
        }
        oval(96,93,70,7,0x362854)
        shape([(160,97),(166,85),(208,85),(215,97)],0x928cbd,ink)
        for x in stride(from: 168, through: 184, by: 5) {
            box(x,87,x+3,90,ink)
            box(x,87,x+2,89,x < 180 ? 0xffba51 : 0xff5c75)
        }
        box(165,92,188,95,ink)
        box(166,93,182,94,0x55f282)
        box(191,87,207,95,ink)
        line([(193,93),(196,91),(198,93),(201,89),(203,92),(206,90)],0x57fafa)
        // A small red rocket rests on its stand.
        oval(19,94,17,3,0x322759)
        shape([(16,72),(7,81),(7,94),(16,86),(24,86),(32,94),(32,81),(24,72)],0xcc355d,ink)
        shape([(19,52),(25,62),(28,73),(25,85),(14,85),(11,73),(13,62)],0xb6b1ed,ink)
        shape([(18,57),(22,65),(21,83),(15,83),(12,73),(14,63)],0xfff3d9)
        shape([(19,52),(25,62),(13,62)],0xf23b5e,ink)
        box(14,84,25,87,ink)
        box(16,86,23,88,0x7272aa)
        oval(19,70,5,5,ink)
        oval(19,70,4,4,0x10aed6)
        box(17,68,19,69,0xc9fbff)
    }

    /// Draw an inclined ellipse in two passes so the planet hides the far arc.
    private func ring(front: Bool) {
        let rings: [RGB] = [0xfa9d70,0xffe2a9,0xfeb163,0x7e4592,0xffd686,0xfff3cd,0xffc364,0xc8789a]
        for j in -22...22 {
            for i in -46...46 {
                let u = Double(i), v = Double(j)
                let x = (u-0.35*v)/1.1225
                let y = (v+0.35*u)/(1.1225*0.26)
                guard front == (y >= 0) else { continue }
                let k = Int(sqrt(x*x+y*y)) - 36
                guard rings.indices.contains(k) else { continue }
                dot(170+i,30+j,front ? rings[k] : blend(rings[k],0x5e2f88,110))
            }
        }
    }

    func orbitMotion(_ frame: Int) {
        for i in 0..<29 {
            let a = (i*67+5)%220, b = (i*41+6)%56
            let phase = (i*5+frame)%30
            if phase < 5 && (a<125 || a>200) {
                star(a,b,phase == 2 ? 1 : 0,0xcffaff)
            }
        }
        let t = frame%68
        if t < 13 {
            let x = 102-t*5, y = t*2
            line([(x+4,y-2),(x+16,y-7)],0xa584fc)
            line([(x,y),(x+7,y-3)],0xcefcff)
            star(x,y,1,0xffffff)
        }
        let x = 168+5*(frame/2%5)
        box(x,87,x+2,89,0xfeffc8)
    }
}
