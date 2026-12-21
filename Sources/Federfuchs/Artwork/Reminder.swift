private func between(_ a: Dot, _ b: Dot, _ step: Int, _ span: Int) -> Dot {
    (a.0 + (b.0 - a.0) * step / span, a.1 + (b.1 - a.1) * step / span)
}

// The paw leads. The loop opens a beat later, then the loose tip follows.
struct WhipPose {
    var paw: Dot
    var grip: Dot
    var loop: [Dot]  // Three cubic Bézier segments starting at the top of the grip.

    static let low = WhipPose(paw: (91,84), grip: (113,69), loop: [
        (138,60),(159,61),(162,48), (165,34),(145,32),(141,43), (136,56),(161,60),(169,40)])
    static let held = WhipPose(paw: (106,71), grip: (123,49), loop: [
        (132,36),(150,52),(161,33), (172,12),(141,9),(136,26), (129,44),(164,48),(175,24)])
    static let extended = WhipPose(paw: (117,79), grip: (141,67), loop: [
        (157,49),(143,26),(170,32), (182,35),(177,16),(187,19), (192,21),(197,21),(201,15)])
    static let slack = WhipPose(paw: (108,73), grip: (128,54), loop: [
        (147,38),(168,49),(172,26), (176,9),(155,10),(154,28), (153,46),(191,41),(189,31)])

    func toward(_ other: WhipPose, _ step: Int, _ span: Int) -> WhipPose {
        WhipPose(paw: between(paw, other.paw, step, span), grip: between(grip, other.grip, step, span),
                 loop: zip(loop, other.loop).map { between($0, $1, step, span) })
    }

    func moved(_ dx: Int, _ dy: Int) -> WhipPose {
        func translate(_ p: Dot) -> Dot { (p.0+dx,p.1+dy) }
        return WhipPose(paw:translate(paw), grip:translate(grip), loop:loop.map(translate))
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
        let action = WhipMotion(frame)
        swingStreak(action.frame,seated:true)
        if !action.behindHead { reminderArm(action) }
    }

    private func reminderArm(_ action: WhipMotion) {
        let pose = action.seated
        let x = 78+action.lean/3
        let a = (x,78), b = ((x+pose.paw.0)/2,84), c = pose.paw
        if !action.overhead { drawLash(pose,flash:action.flash) }
        for (r,color) in [(6,RGB(0x331d29)),(5,coat.shade),(4,coat.main)] {
            for (u,v) in [(a,b),(b,c)] {
                for t in 0...24 {
                    let p = between(u,v,t,24)
                    oval(p.0,p.1-(r == 4 ? 1 : 0),r,r,color)
                }
            }
        }
        drawGrip(pose)
    }

    // Keep the loop and its spark inside the 160-pixel crop of the mini view.
    private func fitCord(_ p: Dot) -> Dot {
        guard compactStrike else { return p }
        if p.0 < 60 { return (24 + p.0 * 3 / 5, p.1) }
        if p.0 > 120 { return (120 + (p.0 - 120) * 52 / 100, p.1) }
        return p
    }

    func drawLash(_ original: WhipPose, flash: Int) {
        var pose = original
        if compactStrike { pose.loop = pose.loop.map(fitCord) }
        let ink: RGB = 0x331d29, brass: RGB = 0xffbb3e
        let cord = pose.cord
        // A chocolate leather braid with a warm edge, tapering to a gold thread.
        for dx in -1...1 {
            for dy in -1...1 where dx != 0 || dy != 0 {
                line(cord.map { ($0.0+dx, $0.1+dy) }, ink)
            }
        }
        for point in cord.prefix(34) { oval(point.0,point.1,2,2,ink) }
        line(Array(cord.prefix(60)), 0xd3692c)
        line(cord.prefix(33).map { ($0.0-1,$0.1-1) },0xffb451)
        line(Array(cord.suffix(14)),brass)
        let end = pose.loop[8]
        oval(end.0,end.1,2,2,ink)
        oval(end.0,end.1,1,1,0xffec83)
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

    // A short reflected streak along the path of the travelling wave.
    func swingStreak(_ frame: Int, seated: Bool) {
        let dx = seated ? 18 : 0
        let paths: [[Dot]]
        switch frame {
        case 21: paths = [[(84,2),(94,4),(101,8),(106,13)],[(108,17),(110,22)]]
        case 22: paths = [[(110,3),(137,6),(152,11),(162,16)],[(166,18),(170,22)]]
        case 23: paths = [[(150,29),(164,32),(177,37)],[(165,26),(179,32)]]
        case 24: paths = [[(174,47),(186,44),(192,41)]]
        default: return
        }
        for path in paths {
            let points = path.map { fitCord(($0.0+dx,$0.1-(seated && frame >= 23 ? 16 : 0))) }
            line(points.map { ($0.0,$0.1+1) },0xed862e)
            line(points,0xfff5a4)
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

extension Pixels {
    /// The haunch stays planted on the table. The chest follows the shoulder
    /// while the plume lifts in opposition to the forward stroke.
    func reminderFox(_ outfit: Int, _ frame: Int) {
        let action = WhipMotion(frame)
        let ink: RGB = 0x38202a, fur = coat.main, red = coat.shade
        let gold = coat.light, white = coat.white, cream = coat.cream
        let wag = 3+action.tail/2
        // Plume and pale tail tip.
        shape([(81,92),(64,96),(51,95),(43,91),(38,85),(35,78),(35,66),
               (38,57),(43,50+wag),(53,44+wag),(52,49+wag),(61,47+wag),
               (58,54),(60,59),(59,65),(56,71),(59,75),(75,77)],ink)
        shape([(79,91),(64,95),(52,94),(44,90),(39,84),(36,77),(36,67),
               (39,58),(44,51+wag),(52,46+wag),(51,51+wag),(59,49+wag),
               (57,54),(59,59),(58,65),(55,71),(58,76),(75,78)],red)
        shape([(37,74),(37,65),(46,56),(56,64),(54,72),(60,79),(73,79),
               (72,89),(63,92),(51,91),(42,86)],fur)
        shape([(37,72),(37,65),(40,58),(44,51+wag),(52,46+wag),(51,51+wag),
               (59,49+wag),(57,54),(59,59),(57,66),(55,63),(53,68),
               (48,63),(45,69),(42,66)],cream)
        shape([(38,66),(41,57),(45,51+wag),(52,46+wag),(51,51+wag),
               (58,49+wag),(56,58),(52,61),(48,59),(46,63),(43,62)],white)
        line([(38,73),(40,80),(45,85),(52,88)],gold)
        let x = 93+action.lean/3, y = 79+action.dip/5
        oval(x,y,23,18,ink)
        oval(x,y,21,16,red)
        oval(x+1,y+2,20,13,fur)
        oval(x+6,y+2,11,13,cream)
        oval(x+6,y+1,9,10,white)
        oval(78,89,10,6,red)
        oval(77,88,9,6,fur)
        box(75,83,79,83,gold)
        oval(87,93,6,3,ink)
        if outfit == 1 {
            let d = x-93
            shape([(69+d,67),(103+d,67),(102+d,76),(91+d,79),(79+d,77),(75,83),
                   (74,91),(63,89),(66,82),(70+d,74)],0x173c3e,ink)
            shape([(70+d,69),(101+d,69),(100+d,74),(92+d,77),(77+d,75),(72,82),
                   (73,90),(64,88),(67,82),(72+d,74)],0x30935f)
            line([(73+d,74),(82+d,75),(94+d,76),(100+d,73)],0xa9d963)
            box(66,84,73,85,0xffd86f)
        }
        if action.overhead { drawLash(action.seated,flash:0) }
        if action.behindHead { reminderArm(action) }
        strikeHead(outfit,action,standing:false)
    }
}
