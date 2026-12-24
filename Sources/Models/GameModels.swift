import UIKit

enum PlantKind: String, CaseIterable, Codable {
    // Base plants
    case sunflower
    case peashooter
    case wallnut
    case cherryBomb
    case potatoMine
    case snowPea
    case repeater
    case chomper

    // Fused plants
    case twinSunflower
    case sunPeashooter
    case peaNut
    case explodeONut
    case frostRepeater
    case gatlingPea
    case flamePea

    var displayName: String {
        switch self {
        case .sunflower: return "Sunflower"
        case .peashooter: return "Peashooter"
        case .wallnut: return "Wall-nut"
        case .cherryBomb: return "Cherry Bomb"
        case .potatoMine: return "Potato Mine"
        case .snowPea: return "Snow Pea"
        case .repeater: return "Repeater"
        case .chomper: return "Chomper"
        case .twinSunflower: return "Twin Sunflower"
        case .sunPeashooter: return "Sun-Pea"
        case .peaNut: return "Pea-Nut"
        case .explodeONut: return "Explode-o-Nut"
        case .frostRepeater: return "Frost Repeater"
        case .gatlingPea: return "Gatling Pea"
        case .flamePea: return "Sun-Flame Pea"
        }
    }

    var sunCost: Int {
        switch self {
        case .sunflower: return 50
        case .peashooter: return 100
        case .wallnut: return 50
        case .cherryBomb: return 150
        case .potatoMine: return 25
        case .snowPea: return 175
        case .repeater: return 200
        case .chomper: return 150
        case .twinSunflower: return 150
        case .sunPeashooter: return 150
        case .peaNut: return 150
        case .explodeONut: return 200
        case .frostRepeater: return 275
        case .gatlingPea: return 350
        case .flamePea: return 225
        }
    }

    var cooldown: TimeInterval {
        switch self {
        case .cherryBomb, .wallnut: return 14.0
        case .potatoMine: return 12.0
        default: return 6.0
        }
    }

    var maxHP: CGFloat {
        switch self {
        case .wallnut: return 3200
        case .peaNut: return 3000
        case .explodeONut: return 2400
        default: return 300
        }
    }

    var fireInterval: TimeInterval? {
        switch self {
        case .peashooter, .snowPea, .sunPeashooter, .peaNut: return 1.45
        case .repeater, .frostRepeater, .flamePea: return 1.45
        case .gatlingPea: return 1.35
        default: return nil
        }
    }

    var shotsPerVolley: Int {
        switch self {
        case .repeater, .frostRepeater, .flamePea: return 2
        case .gatlingPea: return 4
        case .peashooter, .snowPea, .sunPeashooter, .peaNut: return 1
        default: return 0
        }
    }

    var sunProductionInterval: TimeInterval? {
        switch self {
        case .sunflower, .twinSunflower: return 9.0
        case .sunPeashooter: return 11.0
        default: return nil
        }
    }

    var sunProductionAmount: Int {
        switch self {
        case .sunflower, .sunPeashooter: return 25
        case .twinSunflower: return 50
        default: return 0
        }
    }

    var primaryColor: UIColor {
        switch self {
        case .sunflower, .twinSunflower: return UIColor(red: 0.98, green: 0.80, blue: 0.16, alpha: 1)
        case .peashooter, .repeater, .gatlingPea: return UIColor(red: 0.30, green: 0.78, blue: 0.25, alpha: 1)
        case .wallnut: return UIColor(red: 0.65, green: 0.45, blue: 0.25, alpha: 1)
        case .cherryBomb: return UIColor(red: 0.88, green: 0.18, blue: 0.22, alpha: 1)
        case .potatoMine: return UIColor(red: 0.74, green: 0.56, blue: 0.36, alpha: 1)
        case .snowPea, .frostRepeater: return UIColor(red: 0.36, green: 0.78, blue: 0.96, alpha: 1)
        case .chomper: return UIColor(red: 0.58, green: 0.24, blue: 0.76, alpha: 1)
        case .sunPeashooter: return UIColor(red: 0.72, green: 0.88, blue: 0.22, alpha: 1)
        case .peaNut: return UIColor(red: 0.54, green: 0.66, blue: 0.26, alpha: 1)
        case .explodeONut: return UIColor(red: 0.88, green: 0.35, blue: 0.16, alpha: 1)
        case .flamePea: return UIColor(red: 0.96, green: 0.45, blue: 0.14, alpha: 1)
        }
    }

    var shortLabel: String {
        switch self {
        case .sunflower: return "SUN"
        case .peashooter: return "PEA"
        case .wallnut: return "NUT"
        case .cherryBomb: return "BOMB"
        case .potatoMine: return "MINE"
        case .snowPea: return "ICE"
        case .repeater: return "2xPEA"
        case .chomper: return "CHOMP"
        case .twinSunflower: return "2xSUN"
        case .sunPeashooter: return "S-PEA"
        case .peaNut: return "P-NUT"
        case .explodeONut: return "X-NUT"
        case .frostRepeater: return "2xICE"
        case .gatlingPea: return "4xPEA"
        case .flamePea: return "FLAME"
        }
    }

    var isFused: Bool {
        switch self {
        case .twinSunflower, .sunPeashooter, .peaNut, .explodeONut, .frostRepeater, .gatlingPea, .flamePea:
            return true
        default:
            return false
        }
    }

    static var baseSeedBank: [PlantKind] {
        [.sunflower, .peashooter, .wallnut, .potatoMine, .snowPea, .repeater, .cherryBomb, .chomper]
    }
}

enum ZombieKind: String, CaseIterable {
    case regular
    case conehead
    case buckethead

    var maxHP: CGFloat {
        switch self {
        case .regular: return 200
        case .conehead: return 480
        case .buckethead: return 1100
        }
    }

    var speed: CGFloat {
        switch self {
        case .regular: return 24
        case .conehead: return 23
        case .buckethead: return 21
        }
    }

    var damagePerSecond: CGFloat { 60 }

    var bodyColor: UIColor {
        switch self {
        case .regular: return UIColor(red: 0.45, green: 0.56, blue: 0.42, alpha: 1)
        case .conehead: return UIColor(red: 0.88, green: 0.46, blue: 0.18, alpha: 1)
        case .buckethead: return UIColor(red: 0.56, green: 0.62, blue: 0.68, alpha: 1)
        }
    }

    var badgeText: String {
        switch self {
        case .regular: return "Z"
        case .conehead: return "CONE"
        case .buckethead: return "BCKT"
        }
    }
}

enum ProjectileKind {
    case normal
    case frozen
    case sunPea
    case flame

    var damage: CGFloat {
        switch self {
        case .normal: return 25
        case .frozen: return 25
        case .sunPea: return 30
        case .flame: return 45
        }
    }

    var color: UIColor {
        switch self {
        case .normal: return UIColor(red: 0.45, green: 0.92, blue: 0.28, alpha: 1)
        case .frozen: return UIColor(red: 0.48, green: 0.88, blue: 1.0, alpha: 1)
        case .sunPea: return UIColor(red: 1.0, green: 0.88, blue: 0.28, alpha: 1)
        case .flame: return UIColor(red: 1.0, green: 0.42, blue: 0.14, alpha: 1)
        }
    }
}
