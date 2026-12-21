private func between(_ a: Dot, _ b: Dot, _ step: Int, _ span: Int) -> Dot {
    (a.0 + (b.0 - a.0) * step / span, a.1 + (b.1 - a.1) * step / span)
}

// The paw leads. The loop opens a beat later, then the loose tip follows.
struct WhipPose {
    var paw: Dot
    var grip: Dot
    var loop: [Dot]  // Three cubic Bézier segments starting at the top of the grip.

    static let low = WhipPose(paw: (106,84), grip: (126,68), loop: [
        (138,60),(159,61),(162,48), (165,34),(145,32),(141,43), (136,56),(161,60),(169,40)])
    static let held = WhipPose(paw: (106,71), grip: (123,49), loop: [
        (132,36),(150,52),(161,33), (172,12),(141,9),(136,26), (129,44),(164,48),(175,24)])
    static let drawn = WhipPose(paw: (106,68), grip: (119,44), loop: [
        (126,29),(150,43),(152,23), (153,7),(131,7),(128,22), (125,40),(157,49),(169,30)])
    static let swung = WhipPose(paw: (111,73), grip: (136,59), loop: [
        (155,50),(124,18),(155,16), (177,14),(171,34),(158,34), (141,34),(165,12),(178,16)])
    static let extended = WhipPose(paw: (111,75), grip: (136,62), loop: [
        (157,49),(143,26),(170,32), (182,35),(177,16),(187,19), (192,21),(197,21),(201,15)])
    static let slack = WhipPose(paw: (108,73), grip: (128,54), loop: [
        (147,38),(168,49),(172,26), (176,9),(155,10),(154,28), (153,46),(191,41),(189,31)])

    func toward(_ other: WhipPose, _ step: Int, _ span: Int) -> WhipPose {
        WhipPose(paw: between(paw, other.paw, step, span), grip: between(grip, other.grip, step, span),
                 loop: zip(loop, other.loop).map { between($0, $1, step, span) })
    }

    static func at(_ phase: Int) -> WhipPose {
        switch phase {
        case 0..<4: low.toward(held, phase, 4)
        case 8..<11: held.toward(drawn, phase - 8, 3)
        case 11..<13: drawn.toward(swung, phase - 11, 2)
        case 13..<15: swung.toward(extended, phase - 13, 2)
        case 15..<18: extended.toward(slack, phase - 15, 3)
        case 18..<23: slack.toward(held, phase - 18, 5)
        default: held
        }
    }

    var cord: [Dot] {
        var result = [grip]
        let steps = 24
        let denominator = steps * steps * steps
        for j in stride(from: 0, to: loop.count, by: 3) {
            let a = j == 0 ? grip : loop[j-1], b = loop[j], c = loop[j+1], d = loop[j+2]
            for t in 1...steps {
                let u = steps - t
                func component(_ a: Int, _ b: Int, _ c: Int, _ d: Int) -> Int {
                    (a*u*u*u + 3*b*u*u*t + 3*c*u*t*t + d*t*t*t + denominator/2) / denominator
                }
                result.append((component(a.0,b.0,c.0,d.0),component(a.1,b.1,c.1,d.1)))
            }
        }
        return result
    }
}

extension Pixels {
    func whip(_ frame: Int) {
        let phase = min(23, max(0, frame))
        let pose = WhipPose.at(phase)
        drawLash(pose, flash: (14...16).contains(phase) ? (phase == 15 ? 6 : 3) : 0)
        let ink: RGB = 0x331d29
        let (x,y) = pose.paw
        // Shorten the arm's reach on the wind-up. The handle rotates with the paw.
        let elbow = (y+85)/2
        shape([(77,78),(80,74),(84,74),(91,elbow-5),(x-3,y-5),(x+3,y+5),
               (94,elbow+6),(88,elbow+6),(81,elbow+3),(77,82)],ink)
        shape([(78,78),(80,75),(84,75),(91,elbow-4),(x-3,y-3),(x+1,y+4),
               (94,elbow+5),(88,elbow+5),(81,elbow+2),(78,81)],coat.shade)
        shape([(78,78),(80,76),(84,76),(91,elbow-4),(x-4,y-2),(x-2,y+2),
               (92,elbow+2),(87,elbow+2),(80,elbow)],coat.main)
        drawGrip(pose)
    }

    func drawLash(_ pose: WhipPose, flash: Int) {
        let ink: RGB = 0x331d29, brass: RGB = 0xffbb3e
        let cord = pose.cord
        // A chocolate leather braid with a warm edge, tapering to a gold thread.
        for dx in -1...1 {
            for dy in -1...1 where dx != 0 || dy != 0 {
                line(cord.map { ($0.0+dx, $0.1+dy) }, ink)
            }
        }
        for point in cord.prefix(18) { oval(point.0,point.1,2,2,ink) }
        line(Array(cord.prefix(60)), 0xc96332)
        line(Array(cord.suffix(14)), brass)
        if flash > 0 {
            let tip = pose.loop[8]
            let r = flash
            star(tip.0,tip.1,r+1,ink)
            star(tip.0,tip.1,r,brass)
            star(tip.0,tip.1,r-1,0xffffdc)
            for dx in [-1,1] {
                line([(tip.0+dx*5,tip.1-4),(tip.0+dx*9,tip.1-8)],0xffffb0)
            }
        }
    }

    func drawGrip(_ pose: WhipPose) {
        let ink: RGB = 0x331d29, brass: RGB = 0xffbb3e
        let (x,y) = pose.paw
        let end = between(pose.paw,pose.grip,-11,27)
        for i in 0...38 {
            let p = between(end,pose.grip,i,38)
            oval(p.0,p.1,3,3,ink)
        }
        for i in 0...38 {
            let p = between(end,pose.grip,i,38)
            let band = i < 2 || i >= 36 || (30...31).contains(i)
            oval(p.0,p.1,2,2,band ? brass : i % 4 == 0 ? 0x743332 : 0xb75927)
            dot(p.0-1,p.1-1,band ? 0xfff49b : 0xf28d41)
        }

        oval(x,y,8,7,ink)
        oval(x,y-1,6,5,coat.paw)
        box(x-4,y-4,x+1,y-4,coat.pawLight)
        box(x+3,y-4,x+4,y-3,coat.pawLight)
        line([(x+1,y+3),(x+2,y),(x+6,y-1)],ink)
    }
}
