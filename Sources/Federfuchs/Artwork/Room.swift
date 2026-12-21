extension Pixels {
    func room(_ place: Int) {
        guard (0...3).contains(place) else { outdoor(place); return }
        let dark: RGB = 0x4c2830, wood: RGB = 0x96503b
        let trim: [RGB] = [0xb3623e,0x438888,0x76505a,0x50416b]
        box(0,0,219,110,dark)
        panorama(place)
        // The wide window has a sunlit ledge and two narrower side panes.
        for x in [55, 76, 158, 180] {
            box(x,0,x+4,68,dark)
            box(x+1,0,x+3,68,trim[place])
            box(x+3,0,x+3,68,0xe59057)
            box(x+4,0,x+4,68,0xffc175)
        }
        box(53,67,187,81,0x653134)
        box(55,69,183,74,wood)
        box(55,69,183,69,0xeb8552)
        box(51,65,185,67,dark)
        box(51,65,185,66,0xf79a4a)
        box(56,65,184,65,0xffdd88)
        box(54,77,186,80,0x8c4334)

        // Bookcase, tongue-and-groove boards and brass picture hooks.
        for x in stride(from: 0, to: 220, by: 10) where x < 50 || x >= 190 {
            box(x,0,x+8,80,trim[place])
            box(x,0,x+1,80,wood)
            for _ in 0..<5 {
                let a = x+2+random(6), b = random(76)
                box(a,b,a,b+3,wood)
            }
        }
        for x in [0,185] {
            let end = x == 0 ? 53 : 222
            let bottom = x == 0 ? 81 : 26
            box(x,0,end,bottom,dark)
            box(x,0,end-4,bottom-5,0x733934)
            for y in [23,51,79] where y <= bottom {
                var a = x - 2
                while a < end-8 {
                    let w = random(4)+4
                    let colors: [RGB] = [0xa84632,0x2f5f62,0x627950,0xda8445,0xa34538,0x493e54,0xa15d44]
                    let top = y - (random(8)+14)
                    box(a,top,a+w-1,y,dark)
                    box(a+1,top+1,a+w-2,y-1,colors[random(colors.count)])
                    box(a+1,top+2,a+w-2,top+2,0xf7b65e)
                    box(a+1,y-4,a+w-2,y-4,0xe28a4d)
                    if random(3) == 0 { box(a+2,top+5,a+w-3,top+8,0xffce78) }
                    a += w-1
                }
                box(x,y-2,end+1,y+3,dark)
                box(x,y-1,end,y+1,wood)
                box(x,y-1,end,y-1,0xe88949)
            }
            box(end-3,0,end-1,bottom-3,0xb35c36)
            box(end-1,0,end-1,bottom-3,0xec9651)
        }
        // Small pinned print.
        box(192,34,213,55,dark)
        box(193,34,212,53,0xffd995)
        box(195,36,210,49,0xf29b59)
        oval(202,40,2,2,0xffefa1)
        shape([(195,46),(199,42),(206,47),(210,41),(210,49),(195,49)],0x548066)
        box(200,33,205,35,wood)

        decorate(place)
        // Light cord and hanging vines.
        for (x,y) in lights {
            box(x-1,y,x+1,y+3,dark)
            oval(x,y+5,2,2,0xffc05a)
            box(x-1,y+4,x,y+6,0xffffc2)
        }
        line(lights,dark)
        for (x, height) in [(14,11),(27,23),(37,13),(47,32),(56,18),(61,10),(181,16),(189,34),(199,14),(212,26)] where place == 0 || place == 2 || x > 44 {
            let greens: [RGB] = [0x225349,0x347052,0x75983e,0x99ac42]
            box(x,0,x,height,dark)
            for i in stride(from: 0, through: height, by: 4) {
                let s = random(2) == 1 ? 1 : -1
                shape([(x,i),(x+3*s,i-1),(x+5*s,i),(x+4*s,i+4),(x+s,i+3)],greens[random(4)])
                dot(x+2*s,i,0xdacc58)
            }
        }
        desk()
        light(place)
    }

    private func panorama(_ place: Int) {
        let skies: [[RGB]] = [
            [0x64bcc1,0x86d7cd,0xabe2cd,0xe2edbc,0xffeda7,0xffcf84],
            [0x4da5d7,0x6ebfe6,0x90d7f5,0xb7edfa,0xfff7d8,0xffdfa0],
            [0xaa91cb,0xde9ecc,0xffadc1,0xffbeb5,0xffdbbb,0xffecb5],
            [0x242247,0x3b3166,0x614189,0x9958a4,0xd16ca9,0xfa9098]
        ]
        for (index, color) in skies[place].enumerated() {
            box(52,index*7,187,70,color)
        }
        let night = place == 3
        if night {
            for _ in 0..<65 { dot(60+random(120),random(36),0xf0b8f8) }
            oval(138,23,10,10,0xffdf89)
            oval(142,20,8,9,0x614189)
        } else {
            oval(138,24,11,11,0xffed93)
            oval(138,24,9,9,0xffffcf)
            for (x,y) in [(77,26),(111,20),(155,31),(168,18),(131,34)] {
                box(x-15,y,x+14,y+1,0xfff4cc)
                box(x-9,y-2,x+7,y,0xfff4cc)
                box(x-4,y-4,x+3,y,0xfff4cc)
                box(x+17,y,x+20,y,0xffffff)
            }
            for (x,y) in [(116,27),(124,24),(152,20)] {
                line([(x-2,y-1),(x,y+1),(x+2,y-1)],0x97594d)
            }
        }
        let mountains: [RGB] = [0x7fb496,0x90b9d3,0x928bc1,0x683d82]
        shape([(51,37),(70,28),(86,39),(106,26),(127,42),(144,33),(153,40),(170,29),(184,38),(184,70),(51,70)],mountains[place])
        if place == 2 {
            for (x,y) in [(70,28),(106,26),(144,33),(170,29)] {
                shape([(x-12,y+9),(x,y),(x+13,y+10),(x+4,y+7),(x+2,y+9),(x-3,y+5)],0xffefe2)
            }
        }
        if place == 1 {
            box(55,42,184,69,0x3098b8)
            box(55,43,184,49,0x54bdd6)
            for _ in 0..<48 {
                let x = 56+random(120), y = 43+random(22)
                box(x,y,x+random(8),y,0xaaf5f4)
            }
            shape([(132,53),(140,53),(139,55),(134,55)],0x9f4535)
            shape([(136,44),(136,52),(130,52)],0xfff5cf)
            shape([(138,47),(138,52),(141,52)],0xffae57)
            return
        }
        let woods: [[RGB]] = [[0x5e9e79,0x397a66,0x265956],[0,0,0],[0xe3d4ed,0x737ba5,0x46456a],[0x523367,0x362a5d,0x222044]]
        for layer in 0...2 {
            let color = woods[place][layer]
            for x in stride(from: 54, through: 186, by: 4) {
                let y = 48 + layer*11 - abs(128-x)/5 + random(8)
                box(x-2,y,x+2,69,color)
                let height = 4 + random(6) + layer*4
                for i in 0..<height {
                    let width = i / 5 + (i % 5 == 4 ? 1 : 0)
                    box(x-width,y-height+i,x+width,y-height+i,color)
                    if place == 2 && i%5 < 2 {
                        dot(x-width,y-height+i,0xffefee)
                    }
                }
            }
        }
    }
}
