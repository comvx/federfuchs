extension Pixels {
    func decorate(_ place: Int) {
        let ink: RGB = 0x342237
        switch place {
        case 1:
            // Whitewashed wall, timber battens and a rope-bound lifebuoy.
            for x in stride(from: -6, through: 44, by: 10) {
                box(x,0,x+8,75,0xffebb7)
                box(x,0,x+1,75,0xe5b887)
                box(x+2,0,x+2,75,0xfff9d6)
            }
            for y in [3,63] {
                box(0,y,53,y+5,ink)
                box(0,y+1,53,y+4,0x3e7982)
                box(0,y+1,53,y+1,0x6ab7ab)
            }
            line([(12,24),(24,6),(36,24)],ink)
            box(23,5,25,7,ink)
            oval(24,33,17,17,ink)
            oval(24,33,16,16,0xdd4433)
            oval(24,33,15,15,0xff6036)
            for x in [10,37] { box(x-2,29,x+2,36,0xfff8cd) }
            for y in [19,46] { box(20,y-2,27,y+2,0xfff8cd) }
            oval(24,33,10,10,ink)
            oval(24,33,9,9,0xffebb7)
            box(24,24,24,42,ink)
            box(25,25,26,41,0xe5b887)
            line([(10,27),(13,23),(17,20)],0xffba80)
            // A painted lighthouse and its tiny lantern.
            box(188,32,217,57,0x438888)
            box(192,33,214,66,ink)
            box(193,34,213,65,0xffe0a4)
            box(195,36,211,63,0x63bdeb)
            box(195,56,211,63,0x24809a)
            shape([(196,62),(199,58),(204,56),(210,60),(210,63),(196,63)],ink)
            shape([(200,57),(202,42),(205,42),(207,57)],0xffffde)
            box(201,47,205,49,0xdc4430)
            box(201,53,206,55,0xdc4430)
            box(200,40,206,44,ink)
            box(201,41,205,43,0xffe455)
            shape([(199,40),(203,37),(207,40)],0xdf4433)
        case 2:
            // Log wall, knitted stocking and fir branches.
            for x in [0,187] {
                for y in stride(from: 0, to: 79, by: 10) {
                    box(x,y,x+49,y+9,ink)
                    box(x,y,x+49,y+8,0x8f493c)
                    box(x,y+1,x+49,y+3,0xbd6942)
                    box(x,y,x+49,y,0xee945e)
                    let a = x+random(26)
                    box(a,y+5,a+9,y+5,0x693436)
                }
            }
            shape([(15,18),(32,18),(32,39),(24,45),(14,48),(7,45),(7,39),(15,34)],0xd13738,ink)
            box(12,15,34,21,ink)
            box(13,16,33,20,0xfff0ca)
            box(27,22,30,37,0xf56a42)
            oval(12,42,4,4,0xffd5a3)
            star(22,31,3,0xffefc8)
            for x in [19,25] {
                for y in [28,34] { dot(x,y,0xffefc8) }
            }
            box(190,29,218,62,ink)
            box(191,30,217,61,0xad613d)
            box(192,31,216,60,0xf9c784)
            for x in [202,207] {
                line([(x,37),(x,43),(x == 202 ? 197:211,51)],ink)
            }
            shape([(195,53),(200,44),(202,54)],0x39814d,ink)
            shape([(204,53),(210,42),(215,53)],0x39814d,ink)
            oval(204,35,4,3,0xfff9cf)
            for x in [60,81,163] {
                let end = x == 81 ? 157 : x+15
                box(x,62,end,64,0xd9eafa)
                box(x,62,end,62,0xfffffb)
                for i in stride(from: x, to: end, by: 3) {
                    box(i,60+random(3),i+2,61,0xfffffb)
                }
            }
        case 3:
            // Brass telescope, star map, and miniature orrery.
            box(0,0,49,72,0x311e54)
            for _ in 0..<35 { dot(random(49),random(66),0x957cb8) }
            for x in [191,196,214] {
                box(x,30,x,57,0x714f7d)
            }
            box(191,30,216,60,0xd9a551)
            box(192,31,215,59,0x302046)
            oval(204,45,10,10,0x8765b5)
            oval(204,45,9,9,0x402955)
            line([(197,40),(203,41),(207,49),(210,45)],0xd9a551)
            for (x,y) in [(197,40),(203,41),(207,49),(210,45)] { star(x,y,1,0xffdf83) }

            for x in [8,22,38] {
                line([(22,32),(x,66)],0xffbc5d)
                line([(23,32),(x+1,66)],0x98603d)
            }
            oval(22,32,5,5,0xd8a04b)
            shape([(2,33),(34,14),(41,26),(5,38)],0x806393,ink)
            shape([(19,23),(35,13),(42,26),(23,33)],0xffbf49,ink)
            line([(22,23),(35,16)],0xffec95)
            shape([(33,14),(37,11),(45,24),(41,27)],0xbb632c,ink)
            line([(36,13),(42,23)],0xffdb76)
            star(8,16,2,0xffce51)
            star(43,40,1,0xffce51)
        default:
            break
        }
    }
}
