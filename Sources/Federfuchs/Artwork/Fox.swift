extension Pixels {
    func fox(_ outfit: Int, _ sleeping: Bool, _ typing: Bool, _ frame: Int, reminding: Bool = false) {
        let ink: RGB = 0x38202a, fur: RGB = coat.main, red: RGB = coat.shade
        let gold: RGB = coat.light, white: RGB = coat.white, cream: RGB = coat.cream
        let bounce = sleeping ? 1+frame/5%2 : (typing ? frame/12%2 : frame/8%2)-3
        let wag = abs(3-frame/(typing ? 8 : 3)%7)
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
        // Seated squarely behind the keys. Both shoulders stay planted.
        oval(93,79,23,18,ink)
        oval(93,79,21,16,red)
        oval(94,81,20,13,fur)
        oval(99,81,11,13,cream)
        oval(99,80,9,10,white)
        oval(78,89,10,6,red)
        oval(77,88,9,6,fur)
        box(75,83,79,83,gold)
        oval(87,93,6,3,ink)
        if outfit == 1 {
            shape([(69,67),(103,67),(102,76),(91,79),(79,77),(75,83),(74,91),
                   (63,89),(66,82),(70,74)],0x173c3e,ink)
            shape([(70,69),(101,69),(100,74),(92,77),(77,75),(72,82),(73,90),
                   (64,88),(67,82),(72,74)],0x30935f)
            line([(73,74),(82,75),(94,76),(100,73)],0xa9d963)
            box(66,84,73,85,0xffd86f)
        }

        foxHead(outfit, sleeping, typing, frame, bounce: bounce, reminding: reminding)
        if sleeping {
            for i in 0...2 {
                let t = (frame+i*6)%18
                let x = (outfit == 5 || outfit == 6 ? 132 : 120)+t, y = 46-t*2
                let n = t<7 ? 4 : 6
                for offset in [-1,0,1] {
                    for dx in [-1,0,1] {
                        line([(x+dx,y+offset),(x+dx+n,y+offset),(x+dx,y+n+offset),(x+dx+n,y+n+offset)],ink)
                    }
                }
                line([(x,y),(x+n,y),(x,y+n),(x+n,y+n)],white)
            }
        }
    }

    func foxHead(_ outfit: Int, _ sleeping: Bool, _ typing: Bool, _ frame: Int, bounce: Int, reminding: Bool) {
        let ink: RGB = 0x38202a, fur: RGB = coat.main, red: RGB = coat.shade
        let gold: RGB = coat.light, white: RGB = coat.white, cream: RGB = coat.cream
        // Head sits on its own moving layer. Keep its features together.
        func face(_ points: [Dot], _ fill: RGB, _ stroke: RGB? = nil) {
            shape(points.map { ($0.0, $0.1+bounce) }, fill, stroke)
        }
        face([(65,56),(66,46),(63,39),(62,26),(64,20),(69,21),(82,31),
              (87,30),(85,27),(90,28),(96,31),(101,30),(111,22),(115,22),
              (118,31),(117,42),(115,47),(117,54),(121,58),(118,59),
              (122,62),(113,67),(101,71),(89,72),(74,69),(61,62),
              (64,59),(60,58)],ink)
        face([(67,56),(68,46),(65,39),(64,26),(65,22),(69,23),(82,33),
              (90,31),(88,29),(96,33),(102,32),(112,24),(114,24),
              (116,31),(115,42),(113,47),(115,54),(119,57),(116,59),
              (120,62),(112,66),(101,69),(89,70),(74,67),(64,62),
              (67,58),(63,57)],red)
        face([(66,55),(70,46),(68,35),(77,33),(83,34),(90,32),(88,29),
              (96,33),(103,33),(112,29),(113,46),(115,54),(119,57),(116,59),
              (120,62),(111,65),(98,68),(80,64)],fur)
        // Ears, sunlit fur, crown.
        face([(65,35),(64,26),(65,22),(69,23),(76,29),(69,27),(66,38)],coat.classic ? 0x69312b : coat.shade)
        face([(106,29),(112,24),(114,24),(116,31),(115,36),(112,28)],coat.classic ? 0x69312b : coat.shade)
        face([(68,29),(78,36),(71,44),(68,39)],coat.classic ? 0x9b3d30 : 0x884459)
        face([(69,31),(76,36),(73,37),(71,41)],coat.classic ? 0xff9964 : 0xffada2)
        face([(106,34),(113,28),(113,41)],coat.classic ? 0x9b3d30 : 0x884459)
        face([(108,34),(112,31),(111,37)],coat.classic ? 0xff9964 : 0xffada2)
        face([(75,40),(81,34),(89,32),(96,34),(102,33),(106,37),
              (96,35),(87,37),(89,35),(81,37)],gold)
        face([(81,41),(85,39),(83,42)],(coat.classic ? 0xffb544 : coat.light))
        // White cheeks and smile.
        face([(64,57),(71,54),(79,55),(89,59),(96,55),(101,54),(108,58),
              (115,55),(118,57),(116,59),(120,62),(111,66),(101,69),
              (89,70),(74,67),(64,62),(67,59)],cream)
        face([(67,57),(72,55),(79,56),(90,61),(96,55),(101,54),(108,59),
              (114,56),(117,57),(114,59),(118,62),(106,66),(97,68),
              (86,67),(73,63),(68,61),(71,59)],white)
        let y = 51+bounce
        for x in [86,109] {
            if reminding {
                let tilt = x == 86 ? 1 : -1
                for i in 0...1 {
                    line([(x-4, y-8+i-tilt), (x+3, y-8+i+tilt)], ink)
                }
            } else {
                box(x-3,y-7,x+1,y-6,cream)
            }
            if sleeping || (!typing && frame%18 == 14) {
                let eyelid: RGB = coat.dark ? 0x191629 : ink
                line([(x-3,y),(x-2,y+2),(x+1,y+2),(x+3,y)],eyelid)
                box(x-2,y+1,x+2,y+1,eyelid)
            } else {
                if coat.dark { oval(x,y,4,5,coat.light) }
                oval(x,y,3,4,ink)
                box(x,y-3,x+1,y-2,0xffffeb)
                box(x-1,y+2,x,y+3,0x97503a)
            }
            box(x-5,y+5,x,y+6,coat.cheek)
        }
        face([(96,55),(102,55),(102,57),(99,59),(96,57)],ink)
        box(97,y+4,98,y+4,0xa56349)
        line([(95,y+9),(97,y+10),(99,y+8),(101,y+10),(103,y+9)],ink)
        if outfit == 2 {
            face([(74,34),(72,29),(74,23),(81,20),(92,19),(102,22),
                  (107,27),(106,33),(85,36)],0xa72635,ink)
            face([(74,31),(74,25),(81,21),(92,20),(99,22),(104,27),
                  (93,27),(81,32)],0xe0453a)
            box(80,23+bounce,85,24+bounce,0xff9670)
            box(86,16+bounce,89,20+bounce,ink)
        } else if outfit == 3 {
            face([(60,34),(73,30),(85,10),(99,4),(95,12),(106,29),
                  (120,34),(111,37),(85,36),(65,38)],0x403664,ink)
            face([(77,28),(86,11),(96,6),(91,12),(92,23)],0x6450a3)
            face([(74,30),(77,26),(102,25),(105,29)],0xffb33b)
            star(89,17+bounce,2,0xffeb91)
            star(101,28+bounce,2,0xfffa8c)
        } else if outfit >= 4 {
            hat(outfit, bounce)
        }
    }

    func paws(_ typing: Bool, _ frame: Int, reminding: Bool = false) {
        if reminding {
            writingArm(center: 113, side: -1, dy: 0)
            whip(frame)
            return
        }
        // At 12 fps a two-paw cycle spans eight cels. Pause at the top
        // of a small lift, press the key and ease back to rest.
        let stroke = KeyStroke(frame: typing ? frame : 0)
        writingArm(center: 88, side: 1, dy: stroke.left)
        writingArm(center: 113, side: -1, dy: stroke.right)
    }

    private func writingArm(center x: Int, side: Int, dy: Int) {
        let ink: RGB = 0x38202a
        let y = 82+dy
        // Upper arms tuck beneath the cheeks. The outer elbows stay
        // low while each wrist flexes independently over the home row.
        let elbow = side == 1 ? 79 : 117
        // The far shoulder begins just under the right cheek. Its upper
        // contour remains visible even at the carriage's rightmost stop.
        let reach = (x-elbow)*side
        let joint = side == 1 ? 67 : 64
        func arm(_ outline: [Dot], _ tone: RGB) {
            shape(outline.map { (elbow+$0.0*side,$0.1) },tone)
        }
        arm([(-5,75),(-2,joint+4),(6,joint),(9,joint+3),(reach+3,y-2),
             (reach,y+3),(reach-7,y+3),(-4,80)],ink)
        arm([(-4,75),(-1,joint+5),(6,joint+1),(8,joint+3),(reach+2,y-2),
             (reach,y+2),(reach-6,y+2),(-3,79)],coat.shade)
        arm([(-3,75),(0,joint+5),(6,joint+1),(8,joint+4),(reach+1,y-3),
             (reach-4,y),(-2,77)],coat.main)
        box(elbow+2*side-1,71,elbow+2*side+2,71,coat.light)
        oval(x,y,7,4,ink)
        oval(x,y,6,3,coat.paw)
        box(x-3,y-2,x+2,y-2,coat.pawLight)
        for a in [x-1,x+3] { box(a,y+2,a,y+3,ink) }
    }
}
