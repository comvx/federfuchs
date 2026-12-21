import Foundation

/// Shared rhythm for the seated and standing strikes. The knees load before
/// the head dips. The tail follows the weight transfer a few frames later.
struct WhipMotion {
    let frame: Int
    let lean: Int
    let dip: Int
    let tail: Int
    let spread: Int
    let tilt: Int

    init(_ index: Int) {
        frame = max(0,min(DesktopFox.strikeCount-1,index))
        // head x, head y, tail y, stance, angle in degrees
        let keys = Self.weight[frame]
        (lean,dip,tail,spread,tilt) = keys
    }

    private static let weight = [
        (0,0,0,0,0), (1,1,0,1,0), (2,3,0,2,1), (3,4,-1,4,2),
        (4,5,-3,6,3), (4,4,-4,7,2), (3,2,-5,8,0), (1,1,-5,9,-2),
        (-1,1,-4,9,-3), (-3,3,-3,9,-4), (-5,6,0,9,-5), (-6,9,3,9,-6),
        (-7,12,6,9,-7), (-8,14,8,9,-8), (-8,16,10,9,-8), (-8,17,11,9,-8),
        (-8,17,12,9,-8), (-8,17,12,9,-8), (-7,17,12,9,-8), (-4,14,11,9,-6),
        (1,9,10,9,-3), (9,4,6,9,0), (15,2,1,9,4), (18,5,-5,9,8),
        (19,9,-10,9,10), (17,12,-13,9,11), (14,11,-13,8,10), (10,8,-9,7,7),
        (6,5,-5,5,4), (3,2,-2,3,2), (1,1,-1,1,1), (0,0,0,0,0)
    ]

    var closed: Bool { frame == 21 || frame == 22 }
    var flash: Int { frame == DesktopFox.contact ? 8 : 0 }
    var overhead: Bool { (12...18).contains(frame) }
    var behindHead: Bool { (6...11).contains(frame) || (19...21).contains(frame) }

    // The elbow travels first on the forward stroke. For a few frames the
    // leather is still moving backwards above the head as the paw races ahead.
    private static let keys: [(Int,WhipPose)] = [
        (0, WhipPose.carrying),
        (4, WhipPose(paw:(88,87), grip:(109,71), loop:[
            (127,58),(143,71),(151,52), (159,31),(136,26),(128,40), (116,60),(150,73),(164,48)])),
        (6, WhipPose(paw:(88,74), grip:(101,51), loop:[
            (111,35),(143,38),(149,28), (156,13),(134,6),(126,20), (110,46),(153,63),(164,42)])),
        (8, WhipPose(paw:(74,65), grip:(76,39), loop:[
            (81,14),(108,5),(125,9), (143,14),(134,35),(118,32), (102,30),(123,8),(148,19)])),
        (10, WhipPose(paw:(52,64), grip:(46,38), loop:[
            (41,12),(65,5),(85,5), (108,5),(117,16),(111,26), (102,40),(94,9),(128,11)])),
        (12, WhipPose(paw:(21,73), grip:(9,50), loop:[
            (5,26),(22,9),(45,6), (69,3),(90,8),(94,19), (98,31),(74,23),(84,10)])),
        (14, WhipPose(paw:(14,71), grip:(7,46), loop:[
            (1,21),(14,8),(36,6), (60,3),(82,8),(78,18), (72,30),(36,9),(28,20)])),
        (16, WhipPose(paw:(12,68), grip:(6,42), loop:[
            (2,18),(13,8),(35,6), (58,3),(80,9),(76,18), (70,30),(29,7),(14,29)])),
        (18, WhipPose(paw:(12,66), grip:(6,40), loop:[
            (2,18),(12,9),(34,6), (61,3),(78,9),(74,18), (68,31),(25,6),(14,33)])),
        (19, WhipPose(paw:(16,62), grip:(10,36), loop:[
            (7,16),(19,6),(38,5), (57,4),(71,11),(60,15), (46,21),(23,6),(16,39)])),
        (20, WhipPose(paw:(46,59), grip:(41,33), loop:[
            (34,14),(42,7),(60,6), (73,5),(84,6),(69,12), (56,16),(8,0),(6,36)])),
        (21, WhipPose(paw:(79,61), grip:(92,38), loop:[
            (105,12),(91,5),(82,5), (68,4),(73,16),(84,13), (93,10),(50,-3),(26,14)])),
        (22, WhipPose(paw:(98,69), grip:(121,56), loop:[
            (144,42),(139,18),(158,20), (172,21),(164,37),(151,29), (134,18),(121,4),(94,6)])),
        (23, WhipPose(paw:(103,78), grip:(128,69), loop:[
            (145,64),(153,54),(165,53), (179,52),(181,57),(192,49), (199,45),(205,44),(209,42)])),
        (24, WhipPose(paw:(104,86), grip:(130,82), loop:[
            (149,79),(160,66),(169,69), (179,72),(178,59),(188,59), (197,59),(201,51),(206,47)])),
        (25, WhipPose(paw:(101,93), grip:(128,94), loop:[
            (150,96),(166,72),(178,82), (189,92),(185,103),(175,93), (166,84),(186,67),(200,64)])),
        (27, WhipPose(paw:(94,92), grip:(120,86), loop:[
            (136,79),(162,93),(170,78), (180,56),(152,50),(147,69), (141,90),(175,93),(186,84)])),
        (29, WhipPose(paw:(87,83), grip:(108,66), loop:[
            (123,54),(144,75),(152,53), (158,36),(133,27),(126,43), (113,68),(159,84),(169,61)])),
        (31, WhipPose.carrying)
    ]

    var standing: WhipPose {
        for (left,right) in zip(Self.keys,Self.keys.dropFirst()) where frame <= right.0 {
            return left.1.toward(right.1,frame-left.0,right.0-left.0)
        }
        return WhipPose.carrying
    }

    var seated: WhipPose {
        // At the desk there is extra space behind the chair, a shorter reach
        // above the keyboard and a higher target to clear the sheet of paper.
        let base = standing
        switch frame {
        case 0...4: return WhipPose.low.toward(WhipPose.low.moved(3,3),frame,4)
        case 5: return seatedAt(4).toward(seatedAt(6),1,2)
        case 6...21:
            let offset = min(30,21+(frame-6)*3,18+(21-frame)*6)
            let pose = base.moved(offset,-2)
            let depth = max(0,min(5,frame-9,21-frame))
            var path = pose.loop
            // With more room to the left, let the free end travel beyond
            // the shoulder while the hand itself stays close to the elbow.
            path[0].0 -= depth*7
            path[1].0 -= depth*6
            path[2].0 -= depth*2
            path[3].0 -= depth*4
            path[4].0 -= depth*6
            path[5].0 -= depth*7
            path[6].0 -= depth*6
            path[7].0 -= depth*3
            path[8].0 -= depth*7
            path[8].1 += depth*2
            return WhipPose(paw:pose.paw,grip:pose.grip,loop:path)
        case 22: return base.moved(18,4)
        case 23: return WhipPose.extended
        case 24: return WhipPose(paw:(113,78),grip:(139,69),loop:[
            (155,61),(164,49),(170,49), (182,48),(183,38),(193,38), (202,38),(206,29),(208,22)])
        case 25: return WhipPose(paw:(113,81),grip:(139,78),loop:[
            (162,75),(174,53),(186,57), (198,61),(194,75),(181,70), (165,63),(190,48),(205,42)])
        case 26...28: return seatedAt(25).toward(WhipPose.slack,frame-25,3)
        default: return WhipPose.slack.toward(WhipPose.held,frame-28,3)
        }
    }

    private func seatedAt(_ index: Int) -> WhipPose { WhipMotion(index).seated }
}

extension WhipPose {
    static let carrying = WhipPose(paw: (84,79), grip:(99,57), loop: [
        (111,43),(125,56),(136,39), (147,21),(114,19),(111,35), (107,51),(142,61),(148,33)])
}

extension Pixels {
    /// Inverse sampling a rigid head rotation keeps the accessories attached
    /// and the pixels opaque. The tilt pivots just below the eyes.
    func strikeHead(_ outfit: Int, _ action: WhipMotion, standing: Bool) {
        let face = Pixels()
        face.coat = coat
        face.foxHead(outfit,action.closed,false,0,bounce:0,reminding:true)
        let cx = standing ? 56+action.lean : 91+action.lean*2/3
        let cy = standing ? 55+action.dip : 52+(action.dip+1)/2
        let angle = Double(action.tilt) * .pi / 180
        let c = cos(angle), s = sin(angle)
        for dy in -56...26 {
            for dx in -49...49 {
                let sx = 91+Int((Double(dx)*c + Double(dy)*s).rounded())
                let sy = 55+Int((Double(dy)*c - Double(dx)*s).rounded())
                guard (4...72).contains(sy) else { continue }
                let color = face.buffer[sy*220+sx]
                if color != 0 { dot(cx+dx,cy+dy,color) }
            }
        }
    }
}
