extension Pixels {
    func lagoon() {
        bands([(0,0x329bdd),(7,0x46b5e8),(15,0x62cff2),(23,0x8fe2ef),
               (30,0xb9f1f1),(37,0xd6fbe7),(42,0x247cb3),(46,0x178ec4),
               (50,0x21b2cc),(54,0x26c7cc),(60,0x5ee6d7),(66,0xa2f3d9)])
        glow(132,19,30,0xfff999,140)
        oval(132,19,11,11,0xfff184)
        oval(132,19,9,9,0xffffda)
        for (x,y) in [(58,31),(97,34),(200,23)] {
            cumulus(x,y,0xfffdf5,0xd1f5fb)
        }
        for (x,y) in [(64,17),(80,13),(130,32),(168,24),(186,30)] {
            box(x-9,y,x+9,y,0xf3fdff)
            box(x-4,y-1,x+4,y-1,0xf3fdff)
        }
        // Atoll beyond the lagoon.
        shape([(175,42),(185,39),(196,31),(202,36),(209,32),(219,30),(219,43)],0x4ca997)
        shape([(183,43),(202,39),(208,36),(219,33),(219,43)],0x20847e)
        box(181,43,219,43,0xffde8e)
        for _ in 0..<116 {
            let x = random(220), y = 44+random(22)
            box(x,y,x+random(8),y,y < 52 ? 0x56d7e4 : 0xabffed)
        }
        shape([(0,57),(23,61),(41,65),(106,70),(147,68),(186,65),
               (219,57),(219,80),(0,80)],0xfffef6)
        shape([(0,60),(23,64),(41,67),(106,72),(147,70),(186,68),
               (219,60),(219,80),(0,80)],0xffd287)
        shape([(0,63),(23,67),(41,70),(106,75),(147,73),(186,71),
               (219,63),(219,80),(0,80)],0xffe7a7)
        for _ in 0..<49 { dot(random(220),74+random(6),0xf3b46f) }
        palm(26,13,dusk:false)
        for x in [2,10,18,207,218] {
            for _ in 0..<10 {
                let a = x+random(26)-12, b = 52+random(21)
                shape([(x,82),(a-2,b+6),(a,b),(a+4,b+4)],0x237963)
                line([(x,80),(a,b)],0x95c444)
            }
        }
        for (x,y) in [(5,68),(12,65),(20,72),(211,63)] {
            oval(x,y,3,3,0xf4475e)
            box(x-1,y-1,x,y,0xffdc60)
        }
        planks(0xe99954,0xc96a48,0xffc56d,0x914638)
        // Pineapple parasol and striped straw in a fresh coconut.
        let brown: RGB = 0x633331
        oval(184,95,19,3,0x9c4935)
        oval(185,85,13,12,brown)
        oval(185,85,11,11,0x9c5033)
        oval(183,84,9,9,0xc77739)
        for x in [176,180,185,188,192] { box(x,84,x,86+random(6),brown) }
        oval(185,77,11,4,brown)
        oval(185,77,10,3,0xfff6cb)
        oval(185,77,7,1,0xc78447)
        line([(189,77),(192,66),(199,64)],0xdc3054)
        line([(190,77),(193,66),(199,65)],0xffffff)
        line([(181,76),(176,63)],brown)
        shape([(166,72),(175,61),(189,65)],0xd63152)
        shape([(170,70),(175,61),(180,67)],0xff6778)
        shape([(174,69),(175,61),(177,68)],0xffe278)
        // Starfish.
        oval(21,97,14,3,0xaf5741)
        shape([(10,89),(19,90),(23,83),(24,91),(33,94),(24,95),
               (22,101),(19,95),(12,98),(16,93)],0xff633e,0x9a3b37)
        line([(14,90),(20,92),(23,87)],0xffc864)
        dot(22,93,0xffffff)
    }

    func lagoonMotion(_ frame: Int) {
        birds(149,13,frame,0x346081)
        for i in 0..<18 {
            let x = 27+(i*61)%171
            let y = 46+(i*11)%15
            let phase = (frame + 3*i)%16
            let width = abs(8-phase)/2
            box(x-width,y,x+width,y,0xe4ffff)
            if phase == 1 && i%3 == 0 { star(x,y,1,0xffffff) }
        }
        for i in 0..<4 {
            let x = 155 + i*12 + frame%6
            let y = 68-(x-155)/10+frame/3%2
            box(x,y,x+6,y,0xffffff)
        }
        let a = 167 + abs(8-frame/3%17), b = 50 + frame/4%2
        shape([(a-11,b),(a+10,b),(a+6,b+4),(a-7,b+4)],0xa5483e,0x713348)
        box(a-9,b+1,a+8,b+1,0xffb154)
        box(a,b-20,a,b,0x7a5543)
        shape([(a-1,b-18),(a-1,b-2),(a-11,b-2)],0xfffff1)
        shape([(a+2,b-15),(a+2,b-2),(a+9,b-2)],0xffbf47)
        shape([(a+1,b-20),(a+6,b-19),(a+1,b-17)],0xe04648)
        box(a-13,b+5,a+8,b+5,0xe1ffff)
    }
}
