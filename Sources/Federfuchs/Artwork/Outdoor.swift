extension Pixels {
    func outdoor(_ place: Int) {
        switch place {
        case 4: lagoon()
        case 5: orbit()
        case 6: summit()
        case 7: caldera()
        case 8...11: wildLocation(place)
        case 12...15: journeyLocation(place)
        case 16...19: fantasyLocation(place)
        default: room(0)
        }
    }

    func outdoorAmbient(_ place: Int, _ frame: Int) {
        switch place {
        case 4: lagoonMotion(frame)
        case 5: orbitMotion(frame)
        case 6: summitMotion(frame)
        case 7: calderaMotion(frame)
        case 8...11: wildAmbient(place, frame)
        case 12...15: journeyAmbient(place, frame)
        case 16...19: fantasyAmbient(place, frame)
        default: break
        }
    }

    func bands(_ rows: [(Int, RGB)]) {
        for (y, color) in rows { box(0,y,219,110,color) }
    }

    /// A couple of flat-bottomed cumulus clouds painted in two tones.
    func cumulus(_ x: Int, _ y: Int, _ light: RGB, _ shadow: RGB) {
        for (a,b,r) in [(-16,3,4),(-10,5,6),(-4,7,8),(4,6,6),(10,4,4)] {
            oval(x+a,y-b+1,r,r,light)
            oval(x+a+2,y-b+3,r-1,r-1,shadow)
        }
        box(x-27,y-1,x+20,y,light)
        box(x-20,y+1,x+16,y+3,shadow)
        box(x-18,y+4,x+10,y+4,shadow)
        box(x-29,y+3,x-25,y+3,light)
    }

    func birds(_ x: Int, _ y: Int, _ frame: Int, _ color: RGB) {
        for (dx,dy) in [(0,0),(8,-4),(14,1)] {
            let a = x+dx + abs(frame/5%15-7)
            let b = y+dy
            let wing = (frame + dx/2)%10 < 7 ? -1 : 1
            line([(a-2,b+wing),(a,b),(a+2,b+wing)],color)
            dot(a,b+1,color)
        }
    }

    func planks(_ wood: RGB, _ shade: RGB, _ edge: RGB, _ dark: RGB) {
        box(0,80,219,110,dark)
        box(0,81,219,106,wood)
        for _ in 0..<94 {
            let x = random(220), y = random(25)+81
            box(x,y,x+random(14),y,random(2) == 0 ? shade : edge)
        }
        for y in [81,88,97,106] {
            box(0,y,219,y,dark)
            box(0,y+1,219,y+1,edge)
        }
        box(0,108,219,110,shade)
        oval(98,94,73,6,shade)
        oval(99,94,61,5,dark)
    }

    func palm(_ x: Int, _ y: Int, dusk: Bool) {
        let edge: RGB = dusk ? 0x301e41 : 0x2b473b
        let bark: RGB = dusk ? 0x5d2b4a : 0xab5c38
        let rim: RGB = dusk ? 0xa04351 : 0xed9850
        let green: RGB = dusk ? 0x331e46 : 0x167764
        let leaf: RGB = dusk ? 0x632448 : 0x5dab47
        let sun: RGB = dusk ? 0xa43d52 : 0xb6d847
        for h in 0...65 {
            let a = x + (h*h - 132*h)/220
            let w = 3 + h/16
            box(a-w,y+h,a+w,y+h,edge)
            box(a-w+2,y+h,a+w-1,y+h,bark)
            box(a+w-2,y+h,a+w-1,y+h,rim)
            if h%6 == 0 { line([(a-w+1,y+h-2),(a+w,y+h)],edge) }
        }
        // Fronds arch out from the same stem. Vary the teeth toward each tip.
        for (s,dx,dy,rise) in [(-1,15,-22,7),(1,23,-19,8),(-1,39,1,13),(1,41,6,15),(-1,32,22,13),(1,23,25,11)] {
            for i in 0...dx {
                let a = x+i*s
                let b = y + i*dy/dx - 4*rise*i*(dx-i)/(dx*dx)
                let depth = 1 + i*(dx-i)*36/(dx*dx)
                let tooth = depth - (i%6 == 0 ? depth/2 : 0)
                line([(a,b),(a+s*tooth/3,b+tooth)],green)
                box(a,b,a,b+depth/2,leaf)
                if i%4 < 3 { dot(a,b,sun) }
            }
        }
        for (a,b) in [(-4,5),(1,6),(-1,2)] {
            oval(x+a,y+b,3,3,edge)
            oval(x+a+1,y+b-1,2,2,bark)
            box(x+a+1,y+b-2,x+a+2,y+b-2,rim)
        }
    }
}
