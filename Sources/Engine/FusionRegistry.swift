import Foundation

struct FusionRecipe: Identifiable {
    let id = UUID()
    let base: PlantKind
    let addition: PlantKind
    let result: PlantKind
    let summary: String
}

enum FusionRegistry {
    static let recipes: [FusionRecipe] = [
        FusionRecipe(base: .sunflower, addition: .sunflower, result: .twinSunflower, summary: "Double sun output"),
        FusionRecipe(base: .peashooter, addition: .peashooter, result: .repeater, summary: "Fires 2 peas per volley"),
        FusionRecipe(base: .repeater, addition: .peashooter, result: .gatlingPea, summary: "Fires 4 peas per volley"),
        FusionRecipe(base: .peashooter, addition: .sunflower, result: .sunPeashooter, summary: "Shoots peas & generates sun"),
        FusionRecipe(base: .sunflower, addition: .peashooter, result: .sunPeashooter, summary: "Shoots peas & generates sun"),
        FusionRecipe(base: .peashooter, addition: .wallnut, result: .peaNut, summary: "High HP wall that fires peas"),
        FusionRecipe(base: .wallnut, addition: .peashooter, result: .peaNut, summary: "High HP wall that fires peas"),
        FusionRecipe(base: .wallnut, addition: .cherryBomb, result: .explodeONut, summary: "Detonates when eaten"),
        FusionRecipe(base: .cherryBomb, addition: .wallnut, result: .explodeONut, summary: "Detonates when eaten"),
        FusionRecipe(base: .snowPea, addition: .peashooter, result: .frostRepeater, summary: "Fires 2 chilling peas"),
        FusionRecipe(base: .peashooter, addition: .snowPea, result: .frostRepeater, summary: "Fires 2 chilling peas"),
        FusionRecipe(base: .sunPeashooter, addition: .cherryBomb, result: .flamePea, summary: "Fires high-damage flame peas"),
    ]

    static func fuse(existing: PlantKind, incoming: PlantKind) -> PlantKind? {
        recipes.first { $0.base == existing && $0.addition == incoming }?.result
    }
}
