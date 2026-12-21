extension Pixels {
    /// Apply reflected light once to the cached room, never on animation ticks.
    func light(_ place: Int) {
        let tint: [RGB] = [0x49192d,0x226c8e,0x4e377b,0x21144f]
        let strength: [Int] = [0,58,58,119]
        for y in 0..<111 {
            for x in 0..<220 {
                let i = x + y*220
                let daylight = x > 55 && x < 181 && y <= 65
                let amount = daylight ? 0 : strength[place]
                let edge = max(0, abs(110-x) - 72)
                buffer[i] = blend(buffer[i], tint[place], amount + edge)
            }
        }
        for (x,y) in lights {
            glow(x, y+5, 8, 0xffbc47, place == 3 ? 148 : 84)
        }
        glow(172, 59, 30, 0xffca4c, place == 3 ? 132 : 99)
        glow(172, 60, 13, 0xffff9e, 117)
        glow(173, 85, 22, 0xffcc5c, 53)
        if place == 3 { glow(138,23,22,0xfdaec3,55) }
    }

    var lights: [Dot] {
        [(47,0),(67,8),(85,11),(104,9),(122,3),(142,7),(161,10),(179,7),(194,0)]
    }

    private func glow(_ x: Int, _ y: Int, _ radius: Int, _ color: RGB, _ amount: Int) {
        for a in max(0,x-radius)...min(219,x+radius) {
            for b in max(0,y-radius)...min(110,y+radius) {
                let distance = (a-x)*(a-x) + (b-y)*(b-y)
                let opacity = max(0, amount - amount*distance/(radius*radius))
                let i = a + b*220
                buffer[i] = blend(buffer[i],color,opacity*opacity/amount)
            }
        }
    }

    private func blend(_ a: RGB, _ b: RGB, _ opacity: Int) -> RGB {
        let w = RGB(opacity)
        let rb = ((a & 0xff00ff)*(256-w) + (b & 0xff00ff)*w) >> 8
        let g = ((a & 0xff00)*(256-w) + (b & 0xff00)*w) >> 8
        return (rb & 0xff00ff) | (g & 0xff00)
    }
}
