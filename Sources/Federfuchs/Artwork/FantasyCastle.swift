extension Pixels {
    func cloudCourt() {
        bands([(0,0x639adc),(8,0x81b7ef),(17,0x92caf1),(24,0xa6d8f4),(33,0xc5e4f9),
               (40,0xf6e1ef),(49,0xffc8ae),(60,0xcd9bc3),(70,0x997db5)])
        glow(35,20,45,0xffdd92,223)
        oval(35,20,15,15,0xffe990)
        oval(35,20,13,13,0xfffcca)
        let rainbow: [RGB] = [0xe88898,0xffb78f,0xffe592,0x94e8c5,0x86bcf9,0xb7a0da]
        for x in 0..<102 {
            let q = x-64
            let y = q*q/88 + 24
            for (i,c) in rainbow.enumerated() { box(x,y+i*2,x,y+i*2+1,c) }
        }
        cumulus(8,23,0xfff6d3,0xffd8b6)
        cumulus(91,16,0xe9fcff,0xe7e2ff)
        cumulus(218,27,0xfff7e3,0xf5d6e3)
        for x in stride(from: 0, to: 237, by: 27) {
            cumulus(x,53+random(11),0xffedcf,0xefb8c5)
        }
        // Foundations taper away below the floating palace.
        shape([(130,43),(208,43),(194,57),(188,55),(177,66),(174,61),
               (161,72),(150,55),(143,57)],0x80679f,0x594981)
        for (x,h) in [(142,13),(153,20),(165,24),(184,16),(194,11)] {
            shape([(x-8,43),(x+1,43+h),(x+3,43)],0xb889a4)
            line([(x-8,44),(x,42+h)],0xffd8b6)
        }
        // Distant turrets, central keep, then gate and foreground battlements.
        for (x,y,w,h) in [(151,28,4,8),(194,29,5,10),(180,26,5,11),
                           (168,20,7,13),(157,34,6,12),(186,34,6,10)] {
            ivoryTurret(x,y,w,h)
        }
        box(145,37,198,44,0x8f6c8f)
        box(145,38,198,43,0xffdcaa)
        for x in stride(from: 145, through: 198, by: 4) {
            box(x,35,x+2,37,0xfff0c4)
            box(x+2,35,x+2,37,0xb58283)
            dot(x+1,41,0x9f6572)
        }
        for (x,y,w,h) in [(139,34,5,9),(201,35,4,9),(171,33,8,11)] {
            ivoryTurret(x,y,w,h)
        }
        oval(171,40,4,4,0xe9a455)
        box(167,40,175,44,0xe9a455)
        oval(171,40,3,3,0x664475)
        box(168,40,174,44,0x664475)
        box(128,44,209,46,0x82658c)
        box(129,44,208,44,0xffcb79)
        for (x,y) in [(127,53),(208,50),(193,66),(57,64),(11,55)] {
            cumulus(x,y,0xfffadf,0xf6cbcf)
        }
        let bank = [(-2,72,14),(16,67,17),(34,72,13),(58,68,18),(73,71,12),
                    (86,73,13),(103,70,16),(129,69,17),(148,78,14),(169,80,11),
                    (182,80,12),(203,71,15),(219,58,14)]
        for (dx,dy,tone) in [(0,0,RGB(0xfff2cf)),(2,4,0xf4cdd7),(5,10,0xdaabca)] {
            for (x,y,r) in bank { oval(x+dx,y+dy,r,r,tone) }
        }
        for (x,y) in [(14,62),(160,70),(220,55)] {
            cumulus(x,y,0xfffbe5,0xffdfce)
        }
        // Pearl marble desk with carved gold edging and diamond inlays.
        box(0,80,219,110,0x714678)
        box(0,81,219,102,0xeab9b0)
        box(0,82,219,100,0xffe7c4)
        for _ in 0..<41 {
            let x = random(220), y = random(16)+83
            box(x,y,x+random(16),y,0xfff8de)
        }
        oval(96,93,69,6,0xe4a593)
        oval(98,94,62,4,0xb67585)
        box(0,101,219,101,0xfff7a4)
        box(0,102,219,103,0xe99444)
        box(0,105,219,110,0xbb7284)
        for x in stride(from: 0, to: 231, by: 14) {
            line([(x,105),(x+7,110),(x+14,105)],0xffd573)
            star(x,107,1,0xfff8bd)
        }
        // A winged golden lyre and a small pile of sealed scrolls.
        oval(191,95,19,3,0xdda686)
        for x in stride(from: 185, through: 197, by: 3) { box(x,74,x,89,0x984869) }
        for s in [-1,1] {
            for (dy,c) in [(3,RGB(0x633f76)),(2,0xb85a48),(1,0xf29936),(0,0xffea76)] {
                line([(191,89+dy),(191+9*s,85+dy),(191+12*s,73+dy),
                      (191+10*s,69+dy),(191+7*s,70+dy),(191+8*s,73+dy)],c)
            }
            for i in 0...2 {
                let x = 191+s*(20-i*2), y = 70+i*6
                shape([(191+s*11,y+6),(x,y),(x-s*2,y+6),(191+s*11,y+10)],0xfffce2,0xbf7a70)
            }
        }
        box(181,74,201,76,0xb75748)
        box(181,74,201,74,0xffe964)
        box(184,91,198,94,0xae5958)
        box(185,91,197,92,0xffce44)
        star(191,89,2,0xffffcb)
        for (x,y) in [(6,91),(9,84)] {
            box(x,y,x+18,y+6,0x9c5062)
            box(x,y+1,x+16,y+5,0xffcf86)
            box(x+1,y+1,x+15,y+2,0xfff8c2)
            box(x+7,y,x+9,y+6,0xd44555)
            oval(x+17,y+3,3,3,0xac6166)
            oval(x+17,y+3,2,2,0xffde90)
            dot(x+17,y+3,0x8e4a63)
        }
    }

    private func ivoryTurret(_ x:Int, _ y:Int, _ w:Int, _ roof:Int) {
        box(x-w,y,x+w,43,0x6d4c7b)
        box(x-w+1,y,x+w-1,43,0xffeac1)
        box(x+2,y,x+w-1,43,0xce8e8c)
        box(x-w,y+1,x+w,y+2,0xe6a561)
        for a in stride(from: x-w+2, to: x+w, by: 4) {
            box(a,y+5,a+1,y+8,0x724781)
            dot(a,y+4,0xa45f7c)
        }
        shape([(x-w-2,y),(x,y-roof),(x+w+2,y)],0x6a5ab0,0x654274)
        shape([(x-w-1,y-1),(x,y-roof),(x,y-1)],0x5d9edf)
        line([(x-w-1,y-1),(x,y-roof)],0xbedffe)
        box(x-w-2,y,x+w+2,y,0xffd761)
        box(x,y-roof-4,x,y-roof,0x9e5264)
        dot(x,y-roof-5,0xffee87)
    }

    func courtBreeze(_ t: Int) {
        birds(106,14,t,0x6e6698)
        birds(17,37,t+4,0x95628b)
        for (x,y) in [(168,3),(139,21),(194,15)] {
            for i in 1...10 {
                let h = abs((i+t)%8-4)/2
                box(x+i,y+h,x+i,y+h+3-i/5,0xcd3159)
                dot(x+i,y+h,0xff7f68)
            }
        }
        for (i,p) in [(159,16),(191,88),(37,36),(180,10),(56,15),(131,39)].enumerated() {
            fairySpark(p.0,p.1,t+i*5,0xffffc9)
        }
    }
}
