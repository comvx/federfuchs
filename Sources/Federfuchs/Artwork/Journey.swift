extension Pixels {
    func journeyLocation(_ place: Int) {
        switch place {
        case 12: journeyTrain()
        case 13: journeyCafe()
        case 14: journeyOasis()
        case 15: journeyShip()
        default: break
        }
    }

    func journeyAmbient(_ place: Int, _ frame: Int) {
        switch place {
        case 12: journeyTrainMotion(frame)
        case 13: journeyCafeMotion(frame)
        case 14: journeyOasisMotion(frame)
        case 15: journeyShipMotion(frame)
        default: break
        }
    }
}
