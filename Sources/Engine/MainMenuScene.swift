import SpriteKit

final class MainMenuScene: SKScene {
    private var almanacOverlay: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.12, green: 0.25, blue: 0.14, alpha: 1)
        buildBackground()
        buildUI()
    }

    private func buildBackground() {
        let grassStripe = SKShapeNode(rectOf: CGSize(width: size.width, height: 180))
        grassStripe.fillColor = UIColor(red: 0.20, green: 0.45, blue: 0.20, alpha: 1)
        grassStripe.strokeColor = .clear
        grassStripe.position = CGPoint(x: size.width / 2, y: 90)
        addChild(grassStripe)

        let titleCard = SKShapeNode(rectOf: CGSize(width: 640, height: 150), cornerRadius: 22)
        titleCard.fillColor = UIColor(red: 0.18, green: 0.12, blue: 0.08, alpha: 0.92)
        titleCard.strokeColor = UIColor(red: 0.88, green: 0.72, blue: 0.28, alpha: 1)
        titleCard.lineWidth = 4
        titleCard.position = CGPoint(x: size.width / 2, y: size.height - 170)
        addChild(titleCard)

        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "PVZ FUSION iOS"
        title.fontSize = 54
        title.fontColor = UIColor(red: 0.98, green: 0.85, blue: 0.28, alpha: 1)
        title.verticalAlignmentMode = .center
        title.position = CGPoint(x: 0, y: 20)
        titleCard.addChild(title)

        let subtitle = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        subtitle.text = "Native SpriteKit Edition • Tap two plants to fuse"
        subtitle.fontSize = 20
        subtitle.fontColor = UIColor(white: 0.92, alpha: 1)
        subtitle.verticalAlignmentMode = .center
        subtitle.position = CGPoint(x: 0, y: -32)
        titleCard.addChild(subtitle)
    }

    private func buildUI() {
        let playButton = makeButton(
            name: "playButton",
            title: "START ADVENTURE",
            color: UIColor(red: 0.24, green: 0.68, blue: 0.25, alpha: 1),
            size: CGSize(width: 320, height: 74),
            position: CGPoint(x: size.width / 2, y: 270)
        )
        addChild(playButton)

        let almanacButton = makeButton(
            name: "almanacButton",
            title: "FUSION RECIPES",
            color: UIColor(red: 0.52, green: 0.34, blue: 0.18, alpha: 1),
            size: CGSize(width: 280, height: 58),
            position: CGPoint(x: size.width / 2, y: 185)
        )
        addChild(almanacButton)

        let versionLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        versionLabel.text = "v0.1.0 • Build Ready for ESign"
        versionLabel.fontSize = 15
        versionLabel.fontColor = UIColor(white: 0.78, alpha: 1)
        versionLabel.position = CGPoint(x: size.width / 2, y: 40)
        addChild(versionLabel)
    }

    private func makeButton(
        name: String,
        title: String,
        color: UIColor,
        size: CGSize,
        position: CGPoint
    ) -> SKShapeNode {
        let button = SKShapeNode(rectOf: size, cornerRadius: 14)
        button.name = name
        button.fillColor = color
        button.strokeColor = UIColor(white: 1, alpha: 0.45)
        button.lineWidth = 3
        button.position = position

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = title
        label.fontSize = 24
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.name = name
        button.addChild(label)
        return button
    }

    private func toggleAlmanac() {
        if let existing = almanacOverlay {
            existing.removeFromParent()
            almanacOverlay = nil
            return
        }

        let overlay = SKNode()
        overlay.zPosition = 50

        let dim = SKShapeNode(rectOf: size)
        dim.fillColor = UIColor(white: 0, alpha: 0.72)
        dim.strokeColor = .clear
        dim.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dim.name = "closeAlmanac"
        overlay.addChild(dim)

        let panel = SKShapeNode(rectOf: CGSize(width: 780, height: 470), cornerRadius: 18)
        panel.fillColor = UIColor(red: 0.17, green: 0.13, blue: 0.10, alpha: 0.98)
        panel.strokeColor = UIColor(red: 0.90, green: 0.74, blue: 0.30, alpha: 1)
        panel.lineWidth = 3
        panel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.addChild(panel)

        let header = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        header.text = "FUSION RECIPES"
        header.fontSize = 28
        header.fontColor = UIColor(red: 0.98, green: 0.85, blue: 0.30, alpha: 1)
        header.position = CGPoint(x: 0, y: 192)
        panel.addChild(header)

        let uniqueRecipes: [FusionRecipe] = [
            FusionRegistry.recipes[0],
            FusionRegistry.recipes[1],
            FusionRegistry.recipes[2],
            FusionRegistry.recipes[3],
            FusionRegistry.recipes[5],
            FusionRegistry.recipes[7],
            FusionRegistry.recipes[9],
            FusionRegistry.recipes[11]
        ]

        for (idx, recipe) in uniqueRecipes.enumerated() {
            let line = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
            line.text = "\(recipe.base.displayName) + \(recipe.addition.displayName)  →  \(recipe.result.displayName)  (\(recipe.summary))"
            line.fontSize = 17
            line.fontColor = .white
            line.position = CGPoint(x: 0, y: 140 - CGFloat(idx) * 38)
            panel.addChild(line)
        }

        let closeBtn = makeButton(
            name: "closeAlmanac",
            title: "CLOSE",
            color: UIColor(red: 0.72, green: 0.22, blue: 0.22, alpha: 1),
            size: CGSize(width: 180, height: 46),
            position: CGPoint(x: 0, y: -185)
        )
        panel.addChild(closeBtn)

        addChild(overlay)
        almanacOverlay = overlay
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let tapped = nodes(at: loc)

        if tapped.contains(where: { $0.name == "closeAlmanac" }) {
            toggleAlmanac()
            return
        }
        if almanacOverlay != nil { return }

        if tapped.contains(where: { $0.name == "playButton" }) {
            let gameScene = GameScene(size: size)
            gameScene.scaleMode = .aspectFill
            view?.presentScene(gameScene, transition: .fade(withDuration: 0.35))
        } else if tapped.contains(where: { $0.name == "almanacButton" }) {
            toggleAlmanac()
        }
    }
}
