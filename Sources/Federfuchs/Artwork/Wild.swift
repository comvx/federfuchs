extension Pixels {
    func wildLocation(_ place: Int) {
        switch place {
        case 8: fireflyGlade()
        case 9: cherryGarden()
        case 10: polarFjord()
        case 11: lilyPond()
        default: break
        }
    }

    func wildAmbient(_ place: Int, _ frame: Int) {
        switch place {
        case 8: gladeMotion(frame)
        case 9: cherryMotion(frame)
        case 10: fjordMotion(frame)
        case 11: pondMotion(frame)
        default: break
        }
    }

    /// Mirror the banks into the water. Each broken reflection is static
    /// under the animated surface ripples, keeping every frame deterministic.
    func reflectWater(_ y: Int, to end: Int, tint: RGB, depth: Int) {
        for j in 1...(end-y) {
            let offset = random(7)-3
            let amount = depth + 50*j/(end-y)
            for x in 0..<220 {
                let a = min(219,max(0,x+offset))
                let reflected = buffer[(y-j)*220+a]
                dot(x,y+j,blend(reflected,tint,amount))
            }
        }
    }

    /// Clustered crowns, painted back to front from the shaded underside.
    func crown(_ x: Int, _ y: Int, _ radius: Int, _ shade: RGB, _ body: RGB, _ light: RGB) {
        let h = radius*2/3
        oval(x,y,radius,h,shade)
        for _ in 0..<radius*2 {
            let a = random(radius*2)-radius
            let b = random(h)
            oval(x+a,y+b/2-1,radius/4+1,h/3+1,shade)
        }
        oval(x,y-2,radius,h,body)
        for _ in 0..<radius*2 {
            let a = random(radius*2)-radius
            let b = random(h)-h/2
            oval(x+a,y+b-3,radius/4,h/3,body)
        }
        for _ in 0..<radius*2 {
            let a = random(radius*2)-radius
            let b = random(h)-h+abs(a)/4
            box(x+a,y+b-2,x+a+random(4),y+b-1,light)
        }
    }

    func fireflies(_ points: [Dot], _ frame: Int) {
        for (index, point) in points.enumerated() {
            let phase = frame + 17*index
            let x = point.0 + abs(phase%16-8)/2
            let y = point.1 + abs(phase%10-5)/2
            let v = abs(phase%26-13)
            guard v > 2 else { continue }
            glow(x,y,3+v/3,0xe8fd49,15*v)
            if v > 11 {
                star(x,y,1,0xffffc2)
            } else {
                dot(x,y,0xffff9e)
            }
        }
    }
}
