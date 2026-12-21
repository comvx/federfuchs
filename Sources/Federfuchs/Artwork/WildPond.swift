extension Pixels {
    func lilyPond() {
        // Sparkling summer light between the overhanging willow branches.
        bands([(0,0x79dadf),(8,0xb7efe1),(18,0xfdf2ac),(30,0x88ce8c),
               (40,0x54bfa4),(58,0x369d98),(79,0x247b87),(94,0x195b76)])
        glow(115,13,37,0xfffc99,168)
        oval(115,13,10,10,0xffffc9)
        for x in stride(from: -6, to: 227, by: 15) {
            let y = 25-abs(x-116)/10 + random(8)
            crown(x,y,11,0x68ac6d,0x9ed15d,0xe7eb74)
        }
        for x in stride(from: 0, to: 220, by: 10) where x < 59 || x > 130 {
            crown(x,29+random(8),10,0x1c7269,0x40934c,0x8bbd35)
        }
        box(0,36,219,37,0xbfe471)
        for x in stride(from: 0, to: 227, by: 6) {
            let h = 2+abs(x-114)/6+random(16)
            if x<60 || x>179 {
                for i in 0..<h {
                    let a = x+abs(4-i%9)/2
                    box(a,i,a+1,i,0x206149)
                    if i%3==0 {
                        line([(a-1,i),(a-3,i+4)],0x629838)
                        line([(a+1,i),(a+3,i+4)],0x9dca32)
                    }
                }
            }
        }
        for y in stride(from: 38, through: 75, by: 2) {
            let x = 115+random(19)-9
            let w = 3+random(13)
            box(x-w,y,x+w,y,0x93e8af)
            box(x-w/2,y,x+w/2,y,0xfff9a7)
        }
        for _ in 0..<132 {
            let x = random(220), y = 38+random(72)
            let c: RGB = y<54 ? 0xabebbc : (y<78 ? 0x5bddbc : 0x31919f)
            box(x,y,x+random(10),y,c)
        }
        for x in [0,9,16,25,202,215,219] {
            let y = random(20)+16
            box(x,y,x+1,68,0x336845)
            oval(x,y+5,2,8,0x76393a)
            box(x-1,y,x-1,y+9,0xbd6537)
            shape([(x-4,62),(x-9,36),(x,56),(x+7,41),(x+3,64)],0x4c982d)
        }
        for (x,y,r) in [(51,47,10),(129,44,12),(147,47,9),(202,46,18),
                        (1,62,19),(33,69,20),(177,67,33),(218,80,21)] {
            lilyPad(x,y,r)
        }
        lotus(43,52,5)
        lotus(135,43,6)
        lotus(210,76,10)
        for x in [47,52,166,200,212] {
            let y = 42 + random(14)
            box(x,y,x+5,y,0xe5fff0)
        }
        pondFrog()
        // The writing spot is itself a giant floating leaf.
        oval(101,94,89,16,0x0c4b63)
        oval(101,91,89,16,0x22674d)
        oval(101,89,88,16,0x9dcb38)
        oval(101,90,86,15,0x67aa31)
        for (x,y) in [(17,88),(31,99),(74,104),(140,102),(162,100),(184,89),(135,78)] {
            line([(101,92),(x,y)],0xb4dc4f)
        }
        oval(100,94,66,5,0x357040)
        shape([(126,95),(165,101),(145,106)],0x155c79)
        line([(126,95),(156,100)],0xb9dc42)
        lilyPad(8,88,29)
        lotus(14,82,16)
        lilyPad(203,99,34)
        lotus(192,94,13)
        lilyPad(34,107,23)
        for (x,y) in [(28,90),(158,85),(74,101),(176,99),(16,97),(190,102),(60,98)] {
            oval(x,y,2,1,0x398441)
            box(x-1,y-1,x+1,y,0xb3f0ce)
            dot(x-1,y-1,0xffffff)
        }
    }

    private func lilyPad(_ x: Int, _ y: Int, _ radius: Int) {
        let h = radius/3
        oval(x,y+2,radius+1,h,0x155564)
        oval(x,y,radius,h,0x296e41)
        oval(x,y-2,radius,h,0xbdd939)
        oval(x,y-1,radius-1,h,0x7fba32)
        line([(x+radius/2,y-h),(x,y),(x-radius+1,y+1)],0xcfe751)
        shape([(x,y),(x+radius,y+1),(x+radius-1,y+h-2)],0x287978)
    }

    private func lotus(_ x: Int, _ y: Int, _ r: Int) {
        oval(x,y,r,2,0x2a703f)
        for (dx,dy) in [(0,10),(-6,9),(6,9),(-9,7),(9,7),(-10,4),(10,4),(0,7)] {
            let a = x + dx*r/10, b = y - dy*r/10
            let w = max(1,r/4), m = (x+a)/2, n = (y+b)/2
            shape([(x,y),(m-w,n),(a,b),(m+w,n)],0xffbbd3,0xe9427e)
            line([(x,y),(a,b)],0xfff4dd)
        }
        oval(x,y-2,r/3,2,0xff9753)
        box(x-r/4,y-3,x+r/4,y-2,0xffea77)
        line([(x-r,y-2),(x,y+1),(x+r,y-2)],0xff72a3)
    }

    private func pondFrog() {
        let ink: RGB = 0x1c463f
        oval(180,67,21,3,0x477d38)
        for x in [165,195] {
            oval(x,60,7,6,ink)
            oval(x,60,6,5,0x58952e)
        }
        oval(179,57,13,11,ink)
        oval(179,57,12,10,0x83c43c)
        oval(179,59,9,7,0xffed92)
        for x in [167,191] {
            oval(x,65,6,3,ink)
            oval(x,64,5,2,0xafe04f)
            box(x-1,65,x-1,66,0x618c30)
            box(x+2,65,x+2,66,0x618c30)
        }
        oval(179,47,19,11,ink)
        oval(179,47,18,10,0x82bd39)
        oval(179,45,17,9,0xaeeb44)
        for x in [168,190] {
            oval(x,38,7,7,ink)
            oval(x,38,6,6,0xafe83a)
            oval(x,38,4,5,0xfffad9)
            oval(x-1,39,3,4,0x21333b)
            box(x-2,36,x-1,37,0xffffff)
            box(x-2,47,x+2,48,0xff8c70)
        }
        dot(177,44,ink)
        dot(181,44,ink)
        line([(172,48),(176,50),(182,50),(186,48)],ink)
        box(176,51,182,51,0xffed89)
    }

    func pondMotion(_ frame: Int) {
        if frame%21 == 8 {
            for x in [168,190] {
                oval(x,38,5,6,0xafe83a)
                line([(x-4,39),(x,40),(x+4,39)],0x1c463f)
            }
        }
        let x = 142+abs(frame%22-11)
        let y = 20+abs(frame%9-4)
        let h = frame%2 == 0 ? 2 : 4
        line([(x,y),(x+8,y-1)],0x3e4446)
        box(x+1,y,x+7,y,0xde3d67)
        for dy in [-h,h] {
            oval(x+3,y+dy,3,1,0xb0f0f2)
            line([(x+1,y),(x+4,y+dy)],0xfff9e1)
        }
        box(x-1,y-1,x+1,y+1,0x1f484d)
        fireflies([(36,36),(62,21),(113,29),(18,51),(140,52),
                   (160,15),(198,21),(206,61),(171,81),(5,91)],frame)
    }
}
