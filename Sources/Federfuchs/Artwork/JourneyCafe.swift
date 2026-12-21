extension Pixels {
    func journeyCafe() {
        let ink: RGB = 0x352336, cream: RGB = 0xffebc0
        bands([(0,0x667ba0),(23,0x8dabc4),(35,0xadc6d5),(45,0xcdced0),
               (57,0x5e677f),(61,0x72859a),(73,0x50485e)])
        // A misty Paris skyline and the ironwork beyond the boulevard.
        for x in stride(from: 0, through: 219, by: 9) {
            let y = 38 + random(8)
            box(x,y,x+7,57,0x7788a0)
            box(x+4,y-3,x+6,y,0x7788a0)
            for j in [y+2,y+7] { box(x+2,j,x+3,j+2,0xefd197) }
        }
        let tower: RGB = 0x3d435f
        for s in [-1,1] {
            let points = [(0,12),(2,24),(5,34),(10,43),(16,49),(10,49),(5,42),(3,36),(0,30)]
            shape(points.map { (151+s*$0.0,$0.1) },tower)
            line([(151+s*3,32),(151+s*7,39),(151+s*3,39),(151+s*9,43)],0x8191a9)
        }
        for (y,w) in [(24,3),(33,6),(40,10)] {
            box(151-w,y,151+w,y+1,tower)
            for i in stride(from: -w+1,to:w,by:3) { dot(151+i,y,0xffce71) }
        }
        for y in [29,35,37,39] { box(150,y,152,y,0xffba66) }
        for x in 126...168 {
            let y = 49 + abs(x%8-4)/3
            box(x,y,x,56,0x455871)
            if x%4<2 { box(x,52,x,53,0xffca78) }
        }
        box(126,57,167,58,0x27364c)
        // Mansard roofs, dormers, glowing storefronts and sidewalk reflections.
        for (x,y,width,c) in [(5,23,33,0xb58068 as RGB),(39,30,37,0xc49c7e),
                              (77,25,40,0x947078),(178,29,39,0xab8680)] {
            box(x,y,x+width,58,ink)
            box(x+1,y+3,x+width-1,57,c)
            box(x+6,y-8,x+9,y-1,0x674955)
            shape([(x-1,y+3),(x+3,y-4),(x+width-3,y-4),(x+width+1,y+3)],0x384364,ink)
            box(x,y+4,x+width,y+4,cream)
            for dx in stride(from: 5,to:width-3,by:9) {
                for j in stride(from: y+7,through:41,by:9) {
                    box(x+dx-1,j-1,x+dx+4,j+5,0x3e3952)
                    box(x+dx,j,x+dx+3,j+4,random(3)==0 ? 0xfece83 : 0x58617a)
                    box(x+dx+2,j,x+dx+2,j+4,0x3a314c)
                    box(x+dx-2,j+6,x+dx+5,j+6,0xf9c48e)
                }
                box(x+dx,y-2,x+dx+3,y+1,0x786779)
                box(x+dx+1,y-1,x+dx+2,y+1,0xffe697)
            }
            box(x,45,x+width,57,0x36435c)
            for dx in stride(from: 2,to:width-4,by:7) {
                box(x+dx,49,x+dx+4,55,0xffb966)
                box(x+dx,49,x+dx+4,51,0xffe39b)
                for _ in 0..<4 {
                    let a = x+dx+random(5)-2, b = 60+random(10)
                    box(a,b,a+random(5),b,0xfeb76e)
                }
            }
            box(x-1,44,x+width+1,46,0x27616b)
            box(x,47,x+width,47,0x599289)
        }
        for _ in 0..<90 {
            let x = random(216), y = random(11)+59
            box(x,y,x+random(5),y,0x9eafc2)
        }
        for x in [39,172] {
            box(x-1,40,x+1,64,ink)
            box(x-3,62,x+3,64,ink)
            box(x-3,34,x+3,41,ink)
            box(x-2,35,x+2,40,0xffcf69)
            box(x-1,35,x+1,39,0xfffbd2)
            shape([(x-5,34),(x,29),(x+5,34)],ink)
            glow(x,37,12,0xffbe5f,145)
        }
        // A small umbrella crossing the street.
        oval(193,65,8,1,0x3c3958)
        for x in [192,196] { box(x,57,x+1,64,ink) }
        shape([(189,51),(195,51),(199,59),(188,59)],0x245968,ink)
        oval(193,49,3,4,0x4d3041)
        shape([(182,49),(185,44),(190,42),(197,42),(202,45),(204,49)],0xe13c4c,ink)
        shape([(188,48),(192,42),(195,42),(198,48)],0xff6655)
        // Brass window mullions and red scalloped awning.
        for x in [0,55,114,208] {
            box(x,0,x+10,76,ink)
            box(x+2,0,x+8,72,0x935141)
            box(x+2,0,x+3,72,0xffac5f)
            box(x+7,0,x+8,72,0x71323a)
        }
        for i in 0...22 {
            let x = i*10
            oval(x,9,5,5,ink)
            oval(x,9,4,4,i%2==1 ? 0xb62637 : 0xf7bc83)
            box(x-5,0,x+4,9,i%2==1 ? 0xd6343c : cream)
            box(x-5,9,x+4,9,i%2==1 ? 0xff7050 : 0xffffff)
        }
        // Gilded hanging cafe sign, with a steaming demitasse.
        for x in [16,33] { box(x,0,x+1,19,ink) }
        oval(25,29,15,14,ink)
        oval(25,29,14,13,0xffcb75)
        oval(25,29,12,11,0x244c4e)
        oval(31,30,3,2,cream)
        oval(31,30,2,1,0x244c4e)
        shape([(18,28),(30,28),(29,33),(27,35),(21,35),(19,33)],cream)
        box(17,36,31,36,0xffb868)
        for x in [21,25] { line([(x,26),(x+1,24),(x,22)],cream) }
        box(0,70,219,80,ink)
        box(0,71,219,72,0xfbbb75)
        box(0,73,219,77,0x8d4942)
        planks(0xc3774c,0x93503e,0xf09c58,0x572b38)
        // Fresh croissant on a china plate.
        oval(21,95,21,4,0x6b3940)
        oval(20,91,20,6,ink)
        oval(20,91,19,5,cream)
        oval(20,91,16,4,0xbd9783)
        for (x,y,r) in [(8,89,3),(32,89,3),(12,86,4),(28,86,4),(16,84,5),(24,84,5),(20,83,6)] {
            oval(x,y,r,r+1,0x74352a)
            oval(x,y,r-1,r,0xd46b25)
            oval(x,y-2,r-1,r-2,0xffb736)
            box(x-1,y-r+1,x+1,y-r+1,cream)
        }
        // Wide porcelain cappuccino and a milk heart.
        oval(188,97,26,4,0x723945)
        oval(188,94,25,6,ink)
        oval(188,94,24,5,cream)
        oval(187,94,19,4,0xaf6b54)
        oval(204,83,7,6,ink)
        oval(204,83,6,5,cream)
        oval(204,83,4,3,0x7f433a)
        shape([(171,77),(202,77),(200,87),(195,94),(180,94),(174,88)],0xcb9570,ink)
        shape([(172,78),(197,78),(194,89),(190,93),(180,93),(175,87)],cream)
        oval(187,77,16,6,ink)
        oval(187,77,15,5,cream)
        oval(187,77,13,4,0x9b4d2e)
        oval(187,77,10,3,0xd48140)
        line([(181,76),(184,75),(187,77),(190,75),(193,76),(187,80),(181,76)],cream)
        box(184,77,190,78,cream)
    }

    func journeyCafeMotion(_ frame: Int) {
        if frame%12<4 { star(151,15,0,0xffda8b) }
        for i in 0..<92 {
            let phase = (i*17 + frame*(2+i%3))%49
            let x = 11+(i*47+5)%197-phase/12
            let y = 16+phase
            guard x > 11, !(54...66).contains(x), !(113...125).contains(x),
                  x > 44 || y > 44 else { continue }
            let color: RGB = i%5==0 ? 0xe2fbff : 0xaec2d6
            line([(x,y),(x-1,y+1+i%4)],color)
        }
        for i in 0..<3 {
            for h in 0..<11 {
                let t = (i*5+frame+h)%12
                if t<10 { dot(178+i*7+abs(t-5)/2,68-h,0xffedc9) }
            }
        }
    }
}
