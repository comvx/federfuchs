extension Pixels {
    func fantasyLocation(_ place: Int) {
        switch place {
        case 16: crystalCave()
        case 17: cloudCourt()
        case 18: coralGarden()
        case 19: toadstoolVillage()
        default: break
        }
    }

    func fantasyAmbient(_ place: Int, _ frame: Int) {
        // The four short loops also work with absolute timestamps.
        let t = abs(frame % 7200)
        switch place {
        case 16: caveShimmer(t)
        case 17: courtBreeze(t)
        case 18: reefCurrent(t)
        case 19: villageLights(t)
        default: break
        }
    }

    func fairySpark(_ x: Int, _ y: Int, _ t: Int, _ tint: RGB) {
        let size = abs(t % 16 - 8)
        guard size < 5 else { return }
        if size < 2 { star(x,y,2-size,tint) }
        dot(x,y,size < 3 ? 0xfffef0 : tint)
    }
}
