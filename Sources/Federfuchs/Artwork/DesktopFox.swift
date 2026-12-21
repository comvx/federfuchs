import CoreGraphics

enum DesktopPose: Hashable {
    case idle, blink, nap, write(Int), run(Int), jump, land, strike(Int)
}

/// The actor faces right. The stage can mirror the image about the feet for a leftward run.
enum DesktopFox {
    static let pivot = CGPoint(x: 55, y: 128)
    static let impact = CGPoint(x: 209, y: 42)
    static let runCount = 8
    static let writeCount = 4
    static let strikeMilliseconds = [
        44,44,44,44,44,44,44,44,44,44,44,44,44,44, // load
        36,36,36,36,                              // hold
        50,43,36,29,22,                           // accelerate
        60,                                       // contact
        34,36,38,42,44,48,52,56                   // recoil and settle
    ]
    static let strikeCount = strikeMilliseconds.count
    static let contact = 23

    static func image(outfit: Int, pose: DesktopPose, carryingWhip: Bool = true, fur: Int = 0) -> CGImage {
        let canvas = Pixels(height: 150) // grid: ok 220 × 150 pixel animation canvas
        canvas.coat = FoxCoat.at(fur)
        if pose == .nap {
            canvas.curlUp(outfit)
        } else {
            canvas.actor(outfit, Motion(pose, carryingWhip: carryingWhip))
        }
        return canvas.image(transparent: true)
    }
}

private struct Leg {
    var knee: Dot
    var ankle: Dot
    init(_ knee: Dot, _ ankle: Dot) { self.knee = knee; self.ankle = ankle }
}

private struct Motion {
    // The two legs sample the same running stride half a cycle apart.
    static let stride = [
        Leg((73,104),(80,123)), Leg((64,110),(63,123)), Leg((49,111),(44,123)), Leg((43,102),(25,114)),
        Leg((43,99),(20,103)), Leg((52,107),(30,105)), Leg((63,108),(49,115)), Leg((75,99),(69,115))
    ]

    var lean = 0
    var bob = 0
    var tail = 0
    var far = Leg((66,110),(66,123))
    var near = Leg((46,110),(42,123))
    var elbow: Dot = (37,88)
    var paw: Dot = (43,98)
    var farElbow: Dot = (70,86)
    var farPaw: Dot = (73,97)
    var writing: Int?
    var armed: Bool
    var lash = carrying
    var strike: WhipMotion?
    var bracing = false

    static let carrying = WhipPose.carrying
    static let winding = WhipPose(paw:(79,70), grip:(89,45), loop: [
        (92,29),(122,46),(130,28), (138,10),(109,7),(104,23), (97,45),(139,49),(151,29)])

    init(_ pose: DesktopPose, carryingWhip: Bool) {
        armed = carryingWhip
        switch pose {
        case .idle, .nap: break
        case .blink: bracing = true
        case let .write(index):
            armed = false
            let i = (index % 4 + 4) % 4
            writing = i
            lean = 3
            bob = i % 2
            elbow = (48,92)
            paw = (68+i*3,88+i%2)
            farElbow = (73,92)
            farPaw = (91,99)
        case let .run(index):
            let i = (index % 8 + 8) % 8
            let swing = [15,10,0,-10,-15,-10,0,10][i]
            lean = 7
            bob = [-1,3,1,-3][i%4]
            far = Self.stride[i]
            near = Self.stride[(i+4)%8]
            tail = [6,10,12,9,6,3,1,3][i]
            elbow = (43+swing,89+bob)
            paw = (49+swing*2,94+bob-abs(swing))
            farElbow = (70-swing,88+bob)
            farPaw = (72-swing*3/2,94+bob-abs(swing))
            lash = Self.carrying.moved(8-swing/3,bob+2)
        case .jump:
            lean = 5
            bob = -4
            near = Leg((44,107),(26,109))
            far = Leg((72,94),(79,110))
            elbow = (34,76)
            paw = (22,69)
            tail = 12
            farElbow = (80,78)
            farPaw = (94,66)
            lash = Self.winding.moved(10,-4)
        case .land:
            bob = 10
            lean = 5
            tail = -7
            near = Leg((37,109),(33,123))
            far = Leg((78,113),(77,123))
            paw = (33,109)
            elbow = (36,99)
            farElbow = (78,95)
            farPaw = (88,103)
            lash = Self.carrying.moved(9,12)
            bracing = true
        case let .strike(index):
            armed = true
            let action = WhipMotion(index)
            strike = action
            lash = action.standing
            lean = action.lean
            bob = action.dip * 2 / 3
            tail = action.tail
            let spread = action.spread
            near = Leg((46-spread-lean/3,110+bob/3),(42-spread,123))
            far = Leg((66+spread+lean/2,110+bob/3),(66+spread,123))
            elbow = (37+spread-lean,88+bob)
            paw = (43+spread*2-lean*2,98-abs(lean)-spread/2)
            if lean > 8 {
                paw.0 -= (lean-8)/2
                elbow.0 += (lean-8)/2
            }
            bracing = action.closed
        }
    }
}

private extension Pixels {
    func actor(_ outfit: Int, _ motion: Motion) {
        let ink: RGB = 0x38202a, fur: RGB = coat.main, red: RGB = coat.shade
        let white: RGB = coat.white, cream: RGB = coat.cream
        let x = 53 + motion.lean/2, y = 86 + motion.bob
        // The plume sweeps behind the legs. Its white end lags behind the stride.
        let tip = 60 + motion.tail
        shape([(51,y+10),(34,111),(18,108),(9,102),(4,92),(4,tip+17),
               (12,tip+6),(24,tip),(21,tip+6),(29,tip+5),(26,tip+12),
               (31,tip+19),(29,y),(38,y+5),(47,y+2)],ink)
        shape([(48,y+11),(34,109),(19,106),(10,101),(5,92),(5,tip+18),
               (15,tip+8),(27,tip+7),(25,tip+13),(30,tip+19),(28,y+1),
               (39,y+7),(46,y+4)],red)
        shape([(6,tip+19),(16,tip+10),(28,tip+19),(26,y+2),(37,y+9),
               (40,105),(28,105),(16,102),(10,97),(6,88)],fur)
        shape([(5,tip+26),(5,tip+17),(13,tip+7),(22,tip+2),(19,tip+8),
               (27,tip+7),(25,tip+13),(29,tip+20),(27,tip+23),(24,tip+20),
               (20,tip+25),(15,tip+21),(10,tip+28),(9,tip+23)],cream)
        shape([(6,tip+19),(12,tip+10),(20,tip+4),(17,tip+10),(25,tip+8),
               (22,tip+17),(17,tip+20),(15,tip+17),(10,tip+22),(8,tip+18)],white)
        line([(9,94),(14,99),(21,102)],(coat.classic ? 0xffae47 : coat.light))

        // Offset the rear limbs so the nearer paw reads in front of the coat.
        leg((x+7,y+11),motion.far,far:true)
        if motion.strike != nil {
            let fore = motion.lash.paw
            let shoulder = (x + (fore.0 < x ? -10 : 12),y-10)
            let elbow = (fore.0 < x ? fore.0+7 : (shoulder.0+fore.0)/2, max(fore.1,shoulder.1)+5)
            limb([shoulder,elbow,fore],5,red)
        } else if motion.armed {
            limb([(x+13,y-10),(x+20,y-3),motion.lash.paw],5,red)
        } else {
            limb([(x+13,y-10),motion.farElbow,motion.farPaw],5,red)
            desktopPaw(motion.farPaw)
        }
        oval(x,y,18,21,ink)
        oval(x,y,16,20,red)
        oval(x,y-2,15,17,fur)
        oval(x+7,y-1,10,17,cream)
        oval(x+8,y-3,8,15,white)
        leg((x-7,y+11),motion.near,far:false)
        if motion.writing == nil {
            limb([(x-10,y-10),motion.elbow,motion.paw],5,fur)
            desktopPaw(motion.paw)
        }
        if outfit == 1 {
            shape([(x-10,y-17),(x-17,y-11),(x-32,y-10),(x-41,y-16),
                   (x-39,y-7),(x-42,y-4),(x-31,y),(x-12,y-6)],0x23835b,ink)
            box(x-35,y-12,x-33,y-3,0xffd86f)
            oval(x+1,y-13,19,7,ink)
            oval(x+1,y-13,18,6,0x30935f)
            line([(x-14,y-12),(x-1,y-9),(x+15,y-11)],0xa9d963)
        }
        if let action = motion.strike {
            if action.behindHead || action.overhead { drawLash(motion.lash,flash:0) }
            if action.behindHead { drawGrip(motion.lash) }
            strikeHead(outfit,action,standing:true)
        } else {
            desktopFace(outfit, x: motion.lean-35, y: max(-3,motion.bob),
                        closed: motion.bracing, alert: motion.armed)
        }
        if let writing = motion.writing {
            pocketBook(writing, paw:motion.paw)
            limb([(x-10,y-10),motion.elbow,motion.paw],5,fur)
            desktopPaw(motion.paw)
        }
        guard motion.armed else { return }
        if let action = motion.strike { swingStreak(action.frame,seated:false) }
        if motion.strike?.behindHead != true {
            if motion.strike?.overhead != true { drawLash(motion.lash,flash:0) }
            drawGrip(motion.lash)
        }
        if motion.strike?.flash == 8 {
            let u = Int(DesktopFox.impact.x), v = Int(DesktopFox.impact.y)
            for (dx, dy) in [(-12,-10),(-8,11)] {
                star(u+dx,v+dy,3,ink)
                star(u+dx,v+dy,2,0xffe779)
            }
            line([(u+5,v+5),(u+9,v+9)],0xffec79)
            shape([(u-8,v),(u-3,v-2),(u,v-10),(u+3,v-2),(u+9,v),
                   (u+3,v+2),(u,v+10),(u-3,v+2)],0xffc928,ink)
            oval(u,v,3,3,0xfff9d4)
            star(u,v,5,0xfffdef)
        }
    }

    func desktopPaw(_ point: Dot) {
        let (x,y) = point
        oval(x,y,7,6,0x38202a)
        oval(x,y-1,5,4,coat.paw)
        box(x-2,y-4,x+1,y-4,coat.pawLight)
    }

    // Reuse the atelier face and accessories, preserving the exact pixel grid.
    func desktopFace(_ outfit: Int, x: Int, y: Int, closed: Bool, alert: Bool) {
        let face = Pixels()
        face.coat = coat
        face.foxHead(outfit,closed,false,0,bounce:0,reminding:alert)
        for sy in 4...72 {
            for sx in 48...133 {
                let color = face.buffer[sy*220+sx]
                if color != 0 { dot(sx+x,sy+y,color) }
            }
        }
    }

    func curlUp(_ outfit: Int) {
        let ink: RGB = 0x38202a, cream: RGB = coat.cream, white: RGB = coat.white
        oval(45,100,36,27,ink)
        oval(45,100,34,25,coat.shade)
        oval(43,100,33,22,coat.main)
        oval(67,115,21,12,ink)
        oval(67,115,19,10,cream)
        if outfit == 1 {
            shape([(14,85),(20,77),(28,75),(35,80),(37,94),(41,101),
                   (39,107),(32,103),(26,86),(20,87)],0x23835b,ink)
            line([(18,82),(27,78),(33,81)],0xa9d963)
            box(23,78,25,84,0xffd86f)
        }
        desktopFace(outfit,x:-25,y:42,closed:true,alert:false)
        for x in [74,87] { desktopPaw((x,122)) }

        // Tail curled around the tucked paws with the pale end just beneath the chin.
        shape([(30,84),(21,83),(11,88),(6,98),(7,111),(14,121),(29,127),
               (51,128),(64,124),(76,116),(70,116),(76,110),(61,111),
               (45,107),(33,100),(31,94)],coat.shade,ink)
        shape([(27,85),(18,86),(10,93),(8,104),(13,114),(24,121),(43,124),
               (56,123),(61,113),(46,108),(32,101),(30,95)],coat.main)
        line([(13,99),(18,91),(24,90)],(coat.classic ? 0xffae47 : coat.light))
        shape([(37,104),(51,109),(61,112),(73,111),(68,117),(73,117),(61,124),
               (48,127),(41,126),(47,122),(39,118),(45,115)],cream)
        shape([(40,106),(53,110),(61,112),(72,112),(66,117),(70,117),(55,122),
               (46,121),(50,119),(45,116),(49,114)],white)

        for (start,y,r) in [(101,77,5),(109,62,7),(117,43,10)] {
            let x = start + (outfit == 5 || outfit == 6 ? 10 : 0)
            for i in -1...1 {
                for j in -1...1 {
                    line([(x+i,y+j),(x+i+r,y+j),(x+i,y+j+r),(x+i+r,y+j+r)],ink)
                }
            }
            line([(x,y),(x+r,y),(x,y+r),(x+r,y+r)],white)
        }
    }

    func pocketBook(_ stroke: Int, paw: Dot) {
        let ink: RGB = 0x38202a
        // Cloth binding, two open pages and a bookmark.
        shape([(56,82),(76,85),(99,77),(103,100),(80,108),(59,103)],0x145357,ink)
        shape([(58,80),(69,80),(77,83),(87,78),(98,76),(100,97),
               (87,99),(79,104),(71,101),(60,100)],0xffda98,ink)
        shape([(60,81),(69,81),(76,84),(78,101),(69,98),(61,98)],0xfff0c7)
        shape([(78,84),(87,79),(97,77),(99,95),(87,97),(80,101)],0xffffdf)
        for y in [84,88,92] { line([(83,y+3),(94,y)],0xd89e7a) }
        line([(64,94),(65+3*stroke,95)],ink)
        shape([(85,102),(87,111),(89,108),(92,110),(90,100)],0xe94f35,ink)

        // The quill travels with the wrist, returning to the beginning of the line.
        let (x,y) = paw
        func plume(_ points: [Dot], _ color: RGB) {
            shape(points.map { (x+$0.0,y+$0.1) }, color, ink)
        }
        plume([(10,-9),(18,-24),(27,-33),(41,-39),(38,-27),(31,-19),
               (27,-19),(29,-16),(17,-11)],0x31857f)
        line([(x+18,y-19),(x+26,y-28),(x+37,y-36)],0x94e4c7)
        plume([(-5,7),(7,-9),(34,-31),(11,-6)],0xffb73e)
        line([(x-3,y+5),(x+10,y-9),(x+31,y-28)],0xffe891)
    }

    func limb(_ path:[Dot], _ radius:Int, _ color:RGB) {
        for (size,c) in [(radius+1,RGB(0x38202a)),(radius,color)] {
            for (a,b) in zip(path,path.dropFirst()) {
                let length = max(1,abs(b.0-a.0),abs(b.1-a.1))
                for t in 0...length {
                    oval(a.0+(b.0-a.0)*t/length,a.1+(b.1-a.1)*t/length,size,size,c)
                }
            }
        }
        if color == coat.main {
            for (a,b) in zip(path,path.dropFirst()) {
                line([(a.0-2,a.1+2),(b.0-2,b.1+2)],(coat.classic ? 0xe3672e : coat.shade))
                line([(a.0+1,a.1-3),(b.0+1,b.1-3)],(coat.classic ? 0xff9940 : coat.light))
            }
        }
    }

    func leg(_ hip: Dot, _ leg: Leg, far: Bool) {
        let ankle = leg.ankle
        let (x,y) = ankle
        limb([hip,leg.knee,(x,y-2)],5,far ? coat.shade : coat.main)
        oval(x,y-2,6,6,0x38202a)
        oval(x+3,y,9,5,0x38202a)
        oval(x+3,y-1,8,4,far && coat.classic ? 0x592932 : coat.paw)
        box(x+3,y-4,x+7,y-4,(coat.classic ? 0xba6449 : coat.pawLight))
        box(x+7,y,x+7,y+2,0x38202a)
    }
}
