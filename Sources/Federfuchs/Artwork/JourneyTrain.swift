extension Pixels {
    func journeyTrain() {
        let ink: RGB = 0x2b1830, brass: RGB = 0xeaa357
        // Mahogany wall, recessed brass picture window and rails.
        bands([(0,0x492034),(2,0xe69855),(3,0x863a38),(66,0x442338),
               (68,0xfac36a),(69,0x904135),(71,0x381c32)])
        for x in stride(from: 0, to: 220, by: 7) {
            box(x,5,x,65,0x612535)
            box(x+1,5,x+1,65,0xaa5137)
        }
        box(26,0,186,67,ink)
        box(27,1,185,66,brass)
        box(29,2,183,65,0x662439)
        box(31,3,181,64,ink)
        for (y,color) in [(5,0x191947 as RGB),(10,0x242b67),(18,0x364887),
                          (25,0x5765aa),(34,0xac79bd),(43,0xfda3a7)] {
            box(32,y,179,63,color)
        }
        for _ in 0..<86 {
            dot(39+random(136),6+random(25),random(3)==0 ? 0xffeda9 : 0x899ce0)
        }
        glow(142,17,22,0x98f8ff,105)
        oval(142,17,9,9,0x94cefd)
        oval(142,17,8,8,0xf9f8d1)
        for (x,y) in [(138,17),(144,22),(142,13)] { oval(x,y,1,1,0xece7c4) }
        for (x,y) in [(46,22),(92,14),(124,23),(159,18),(172,23)] {
            box(x-8,y,x+10,y,0x6d75b2)
            box(x-4,y-1,x+6,y-1,0x5960a6)
        }
        journeyLandscape(0)
        // Velvet curtains, drawn back with cords at the window's corners.
        for side in [-1,1] {
            func panel(_ points: [Dot], _ fill: RGB, _ border: RGB? = nil) {
                shape(points.map { (106+side*$0.0,$0.1) },fill,border)
            }
            panel([(86,0),(48,0),(52,9),(61,20),(74,31),(69,61),(75,63),(86,63)],0x671b3c,ink)
            panel([(82,0),(55,0),(57,9),(71,24),(80,30),(75,54),(79,62),(83,62)],0xa83042)
            panel([(66,0),(58,0),(63,9),(76,24)],0xdb5350)
            panel([(79,0),(72,0),(79,20)],0x671b3c)
            panel([(86,32),(73,30),(73,33),(86,36)],brass,ink)
            panel([(75,34),(73,43),(77,43)],0xffcf7a)
        }
        // Embroidered sleeping-car upholstery with diamond stitching.
        for x in [-10,175] {
            box(x,46,x+61,83,ink)
            box(x,47,x+61,47,brass)
            box(x,49,x+61,79,0x7a2140)
            box(x,49,x+61,51,0xca4351)
            for i in 0...4 {
                let a = x + 1+i*12
                line([(a,53),(a+6,60),(a,68),(a+6,75)],0x481935)
                line([(a+12,53),(a+6,60),(a+12,68),(a+6,75)],0xb63845)
                for y in [60,75] { box(a+5,y,a+6,y+1,brass) }
            }
        }
        // Brass-lined luggage rack with strapped travelling cases.
        for (x,y,color) in [(0,6,0x39706a as RGB),(1,21,0xaa5836)] {
            box(x+8,y-3,x+18,y,ink)
            box(x+9,y-2,x+17,y,brass)
            box(x,y,x+27,y+13,ink)
            box(x+1,y+1,x+26,y+12,color)
            box(x+1,y+1,x+26,y+1,0xf7bb71)
            box(x+1,y+5,x+26,y+5,ink)
            for dx in [4,21] {
                box(x+dx,y+1,x+dx+2,y+12,0x592936)
                box(x+dx,y+5,x+dx+2,y+7,brass)
            }
            box(x+11,y+5,x+15,y+8,0xffcc76)
        }
        box(0,35,31,38,ink)
        box(0,35,31,36,brass)
        box(49,49,51,79,ink)
        box(49,49,49,79,0xe09666)
        for y in [70,74,78] { box(51,y,174,y,y==70 ? 0xc56f40 : 0x6d2b36) }
        // An enamel reading lamp casts an amber pool on the writing table.
        planks(0x96503b,0x63303b,0xb76b41,0x412034)
        oval(194,90,18,4,ink)
        oval(194,89,15,3,brass)
        oval(194,88,12,2,0x934031)
        box(190,52,198,87,ink)
        box(192,52,197,86,0xb36233)
        box(193,53,194,85,0xffda72)
        for y in [63,82] { oval(194,y,5,2,brass) }
        box(207,53,207,68,ink)
        oval(207,69,1,2,0xffd36b)
        oval(194,54,8,6,0xfff9a6)
        oval(194,32,3,4,ink)
        oval(194,31,2,2,0xffcb70)
        shape([(172,54),(181,35),(207,35),(216,54)],0xfb9337,ink)
        for i in -4...4 {
            line([(194+3*i,36),(194+5*i,53)],0xffdf6a)
        }
        box(172,53,216,56,ink)
        box(173,54,215,55,0xffed78)
        glow(193,56,30,0xffb534,134)
        glow(192,85,25,0xffb244,79)
        // Punched rail ticket and chained pocket watch.
        shape([(0,84),(27,80),(31,91),(3,96)],0xffdb97,ink)
        for y in [85,87,89] { line([(5,y+1),(18,y-1)],0xad5739) }
        for y in stride(from: 82, through: 90, by: 2) { dot(21,y,ink) }
        line([(24,87),(31,89),(32,94),(39,99),(45,100),(52,97)],brass)
        oval(24,88,2,2,ink)
        oval(24,97,9,9,ink)
        oval(24,97,8,8,brass)
        oval(24,97,6,6,0xffefb4)
        line([(21,94),(24,97),(27,93)],ink)
    }

    private func journeyLandscape(_ frame: Int) {
        // Column clipping keeps the moving view inside the brass window.
        // Distant snow peaks crawl past more slowly than the nearest pines.
        for x in 38...172 {
            let far = x + frame/3
            let peak = 28 + abs(far%66-33)/2 + abs(far%15-7)/2
            let near = 38 + abs((x+frame)%49-24)/2
            // At the left edge the upholstery rises in front of the window.
            let bottom = x<52 ? 45 : 62
            box(x,27,x,bottom,0x636ab0)
            box(x,32,x,bottom,0x9073b7)
            box(x,38,x,bottom,0xca83b6)
            box(x,peak,x,bottom,far%66<33 ? 0x545a9b : 0x383e82)
            if peak < 37 {
                box(x,peak,x,peak+abs(far%9-4),far%66<33 ? 0xa9bdf1 : 0x697bc8)
            }
            box(x,near,x,bottom,0x2c3069)
            guard bottom==62 else { continue }
            let road = x + frame*2
            let roof = 52 + abs(road%12-6)/2 + (road/12)%3
            box(x,roof,x,62,0x1c1f48)
            if road%12<7 && road%3<2 { box(x,56,x,57,0xffc772) }
            let tree = x + frame*4
            let trunk = abs(tree%25-12)
            if trunk<8 {
                let tip = 40+(tree/25)%5
                for j in 0..<3 where trunk < j*2+4 {
                    let y = tip+j*4+trunk*2
                    box(x,y,x,min(62,tip+j*6+6),0x151735)
                }
                if trunk<2 { box(x,tip+4,x,62,0x151735) }
            }
            box(x,61,x,62,0x111531)
        }
    }

    func journeyTrainMotion(_ frame: Int) {
        journeyLandscape(frame)
        for (x,y) in [(69,16),(116,14),(157,8)] {
            let t = (frame+x)%16
            if t < 5 { star(x,y,t==2 ? 1 : 0,0xfffbc5) }
        }
    }
}
