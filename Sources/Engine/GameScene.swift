import SpriteKit

private final class PlantEntity {
    let row: Int
    let col: Int
    var kind: PlantKind
    var hp: CGFloat
    var fireTimer: TimeInterval = 0
    var sunTimer: TimeInterval = 0
    var fuseAnimDone: Bool = false
    let node: SKNode
    let bodyNode: SKShapeNode
    let titleLabel: SKLabelNode
    let hpBar: SKShapeNode

    init(row: Int, col: Int, kind: PlantKind, position: CGPoint, tileSize: CGSize) {
        self.row = row
        self.col = col
        self.kind = kind
        self.hp = kind.maxHP

        let root = SKNode()
        root.position = position
        root.zPosition = 10

        let body = SKShapeNode(rectOf: CGSize(width: tileSize.width * 0.72, height: tileSize.height * 0.72), cornerRadius: 14)
        body.fillColor = kind.primaryColor
        body.strokeColor = kind.isFused ? UIColor(red: 1, green: 0.9, blue: 0.25, alpha: 1) : .white
        body.lineWidth = kind.isFused ? 3.5 : 2
        root.addChild(body)

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = kind.shortLabel
        label.fontSize = 14
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        root.addChild(label)

        let hpBar = SKShapeNode(rectOf: CGSize(width: tileSize.width * 0.62, height: 5), cornerRadius: 2)
        hpBar.fillColor = UIColor(red: 0.22, green: 0.92, blue: 0.30, alpha: 1)
        hpBar.strokeColor = .clear
        hpBar.position = CGPoint(x: 0, y: tileSize.height * 0.40)
        root.addChild(hpBar)

        self.node = root
        self.bodyNode = body
        self.titleLabel = label
        self.hpBar = hpBar
    }

    func refreshAppearance() {
        bodyNode.fillColor = kind.primaryColor
        bodyNode.strokeColor = kind.isFused ? UIColor(red: 1, green: 0.9, blue: 0.25, alpha: 1) : .white
        bodyNode.lineWidth = kind.isFused ? 3.5 : 2
        titleLabel.text = kind.shortLabel
        updateHPBar()
    }

    func updateHPBar() {
        let ratio = max(0, min(1, hp / kind.maxHP))
        hpBar.xScale = ratio
        hpBar.fillColor = ratio > 0.45
            ? UIColor(red: 0.22, green: 0.92, blue: 0.30, alpha: 1)
            : UIColor(red: 0.95, green: 0.28, blue: 0.22, alpha: 1)
    }
}

private final class ZombieEntity {
    let row: Int
    let kind: ZombieKind
    var hp: CGFloat
    var slowTimer: TimeInterval = 0
    let node: SKNode
    let bodyNode: SKShapeNode
    let hpBar: SKShapeNode

    init(row: Int, kind: ZombieKind, position: CGPoint) {
        self.row = row
        self.kind = kind
        self.hp = kind.maxHP

        let root = SKNode()
        root.position = position
        root.zPosition = 15

        let body = SKShapeNode(rectOf: CGSize(width: 44, height: 68), cornerRadius: 10)
        body.fillColor = kind.bodyColor
        body.strokeColor = UIColor(white: 0.15, alpha: 1)
        body.lineWidth = 2
        root.addChild(body)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = kind.badgeText
        label.fontSize = 12
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        root.addChild(label)

        let hpBar = SKShapeNode(rectOf: CGSize(width: 42, height: 5), cornerRadius: 2)
        hpBar.fillColor = UIColor(red: 0.95, green: 0.25, blue: 0.25, alpha: 1)
        hpBar.strokeColor = .clear
        hpBar.position = CGPoint(x: 0, y: 40)
        root.addChild(hpBar)

        self.node = root
        self.bodyNode = body
        self.hpBar = hpBar
    }

    func updateVisuals() {
        let ratio = max(0, min(1, hp / kind.maxHP))
        hpBar.xScale = ratio
        bodyNode.fillColor = slowTimer > 0
            ? UIColor(red: 0.42, green: 0.78, blue: 0.96, alpha: 1)
            : kind.bodyColor
    }
}

private final class ProjectileEntity {
    let row: Int
    let kind: ProjectileKind
    let speed: CGFloat = 340
    let node: SKShapeNode

    init(row: Int, kind: ProjectileKind, position: CGPoint) {
        self.row = row
        self.kind = kind
        let pea = SKShapeNode(circleOfRadius: kind == .flame ? 10 : 8)
        pea.fillColor = kind.color
        pea.strokeColor = .white
        pea.lineWidth = 1.5
        pea.position = position
        pea.zPosition = 20
        self.node = pea
    }
}

private final class SunEntity {
    let amount: Int
    let targetY: CGFloat
    var lifetime: TimeInterval = 11.0
    let node: SKShapeNode

    init(amount: Int, start: CGPoint, targetY: CGFloat) {
        self.amount = amount
        self.targetY = targetY

        let circle = SKShapeNode(circleOfRadius: amount >= 50 ? 24 : 20)
        circle.fillColor = UIColor(red: 1.0, green: 0.86, blue: 0.18, alpha: 1)
        circle.strokeColor = UIColor(red: 1.0, green: 0.62, blue: 0.10, alpha: 1)
        circle.lineWidth = 3
        circle.position = start
        circle.zPosition = 40
        circle.name = "sunToken"

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = "\(amount)"
        label.fontSize = 14
        label.fontColor = UIColor(red: 0.42, green: 0.24, blue: 0.04, alpha: 1)
        label.verticalAlignmentMode = .center
        label.name = "sunToken"
        circle.addChild(label)

        self.node = circle
    }
}

final class GameScene: SKScene {
    private let rows = 5
    private let cols = 9
    private let tileSize = CGSize(width: 96, height: 92)
    private lazy var gridOrigin = CGPoint(x: 165, y: 58)

    private var sunCount = 150
    private var selectedPlant: PlantKind?
    private var shovelActive = false
    private var cooldowns: [PlantKind: TimeInterval] = [:]

    private var plants: [PlantEntity] = []
    private var zombies: [ZombieEntity] = []
    private var projectiles: [ProjectileEntity] = []
    private var suns: [SunEntity] = []
    private var lawnmowers: [Int: SKShapeNode] = [:]

    private var lastUpdateTime: TimeInterval = 0
    private var skySunTimer: TimeInterval = 5.5
    private var waveSpawnTimer: TimeInterval = 7.0
    private var zombiesSpawned = 0
    private let totalWaveZombies = 22
    private var zombiesDefeated = 0
    private var isGameOver = false

    private var sunLabel: SKLabelNode!
    private var waveLabel: SKLabelNode!
    private var hintLabel: SKLabelNode!
    private var seedCardNodes: [PlantKind: SKShapeNode] = [:]
    private var shovelButton: SKShapeNode!

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.14, green: 0.30, blue: 0.14, alpha: 1)
        buildLawn()
        buildLawnmowers()
        buildHUD()
        updateSeedCardsUI()
    }

    private func centerOfTile(row: Int, col: Int) -> CGPoint {
        CGPoint(
            x: gridOrigin.x + (CGFloat(col) + 0.5) * tileSize.width,
            y: gridOrigin.y + (CGFloat(row) + 0.5) * tileSize.height
        )
    }

    private func tileAt(point: CGPoint) -> (row: Int, col: Int)? {
        let dx = point.x - gridOrigin.x
        let dy = point.y - gridOrigin.y
        guard dx >= 0, dy >= 0 else { return nil }
        let col = Int(dx / tileSize.width)
        let row = Int(dy / tileSize.height)
        guard row >= 0, row < rows, col >= 0, col < cols else { return nil }
        return (row, col)
    }

    private func buildLawn() {
        for r in 0..<rows {
            for c in 0..<cols {
                let isLight = (r + c) % 2 == 0
                let tile = SKShapeNode(rectOf: tileSize)
                tile.fillColor = isLight
                    ? UIColor(red: 0.32, green: 0.64, blue: 0.24, alpha: 1)
                    : UIColor(red: 0.26, green: 0.56, blue: 0.20, alpha: 1)
                tile.strokeColor = UIColor(white: 1, alpha: 0.10)
                tile.lineWidth = 1
                tile.position = centerOfTile(row: r, col: c)
                tile.zPosition = 1
                addChild(tile)
            }
        }
    }

    private func buildLawnmowers() {
        for r in 0..<rows {
            let mower = SKShapeNode(rectOf: CGSize(width: 44, height: 34), cornerRadius: 8)
            mower.fillColor = UIColor(red: 0.82, green: 0.18, blue: 0.18, alpha: 1)
            mower.strokeColor = .white
            mower.lineWidth = 2
            mower.position = CGPoint(x: gridOrigin.x - 42, y: centerOfTile(row: r, col: 0).y)
            mower.zPosition = 12
            addChild(mower)
            lawnmowers[r] = mower
        }
    }

    private func buildHUD() {
        let bar = SKShapeNode(rectOf: CGSize(width: size.width - 32, height: 82), cornerRadius: 14)
        bar.fillColor = UIColor(red: 0.25, green: 0.16, blue: 0.09, alpha: 0.95)
        bar.strokeColor = UIColor(red: 0.62, green: 0.44, blue: 0.24, alpha: 1)
        bar.lineWidth = 3
        bar.position = CGPoint(x: size.width / 2, y: size.height - 52)
        bar.zPosition = 30
        addChild(bar)

        let sunBox = SKShapeNode(rectOf: CGSize(width: 96, height: 64), cornerRadius: 10)
        sunBox.fillColor = UIColor(red: 0.18, green: 0.12, blue: 0.06, alpha: 1)
        sunBox.strokeColor = UIColor(red: 0.98, green: 0.82, blue: 0.20, alpha: 1)
        sunBox.lineWidth = 2
        sunBox.position = CGPoint(x: 82, y: size.height - 52)
        sunBox.zPosition = 32
        addChild(sunBox)

        sunLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        sunLabel.text = "☀ \(sunCount)"
        sunLabel.fontSize = 22
        sunLabel.fontColor = UIColor(red: 1.0, green: 0.88, blue: 0.28, alpha: 1)
        sunLabel.verticalAlignmentMode = .center
        sunLabel.position = sunBox.position
        sunLabel.zPosition = 33
        addChild(sunLabel)

        let startX: CGFloat = 190
        let cardSpacing: CGFloat = 92
        for (idx, kind) in PlantKind.baseSeedBank.enumerated() {
            let card = SKShapeNode(rectOf: CGSize(width: 84, height: 64), cornerRadius: 8)
            card.fillColor = kind.primaryColor.withAlphaComponent(0.88)
            card.strokeColor = .white
            card.lineWidth = 2
            card.position = CGPoint(x: startX + CGFloat(idx) * cardSpacing, y: size.height - 52)
            card.zPosition = 32
            card.name = "seed_\(kind.rawValue)"

            let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
            title.text = kind.shortLabel
            title.fontSize = 13
            title.fontColor = .white
            title.position = CGPoint(x: 0, y: 8)
            title.name = card.name
            card.addChild(title)

            let cost = SKLabelNode(fontNamed: "AvenirNext-Heavy")
            cost.text = "\(kind.sunCost)"
            cost.fontSize = 14
            cost.fontColor = UIColor(red: 1, green: 0.94, blue: 0.50, alpha: 1)
            cost.position = CGPoint(x: 0, y: -16)
            cost.name = card.name
            card.addChild(cost)

            addChild(card)
            seedCardNodes[kind] = card
        }

        shovelButton = SKShapeNode(rectOf: CGSize(width: 78, height: 64), cornerRadius: 10)
        shovelButton.fillColor = UIColor(red: 0.42, green: 0.44, blue: 0.48, alpha: 1)
        shovelButton.strokeColor = .white
        shovelButton.lineWidth = 2
        shovelButton.position = CGPoint(x: startX + CGFloat(PlantKind.baseSeedBank.count) * cardSpacing + 4, y: size.height - 52)
        shovelButton.zPosition = 32
        shovelButton.name = "shovelButton"

        let shovelTxt = SKLabelNode(fontNamed: "AvenirNext-Bold")
        shovelTxt.text = "SHOVEL"
        shovelTxt.fontSize = 13
        shovelTxt.fontColor = .white
        shovelTxt.verticalAlignmentMode = .center
        shovelTxt.name = "shovelButton"
        shovelButton.addChild(shovelTxt)
        addChild(shovelButton)

        let menuBtn = SKShapeNode(rectOf: CGSize(width: 82, height: 42), cornerRadius: 8)
        menuBtn.fillColor = UIColor(red: 0.55, green: 0.22, blue: 0.20, alpha: 1)
        menuBtn.strokeColor = .white
        menuBtn.lineWidth = 1.5
        menuBtn.position = CGPoint(x: size.width - 74, y: size.height - 52)
        menuBtn.zPosition = 32
        menuBtn.name = "menuButton"

        let menuLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        menuLabel.text = "MENU"
        menuLabel.fontSize = 14
        menuLabel.fontColor = .white
        menuLabel.verticalAlignmentMode = .center
        menuLabel.name = "menuButton"
        menuBtn.addChild(menuLabel)
        addChild(menuBtn)

        waveLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        waveLabel.text = "Zombies: 0/\(totalWaveZombies)"
        waveLabel.fontSize = 16
        waveLabel.fontColor = .white
        waveLabel.horizontalAlignmentMode = .right
        waveLabel.position = CGPoint(x: size.width - 28, y: 20)
        waveLabel.zPosition = 32
        addChild(waveLabel)

        hintLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        hintLabel.text = "Tip: Plant on top of another plant to FUSE!"
        hintLabel.fontSize = 16
        hintLabel.fontColor = UIColor(red: 1.0, green: 0.92, blue: 0.55, alpha: 1)
        hintLabel.horizontalAlignmentMode = .left
        hintLabel.position = CGPoint(x: 165, y: 20)
        hintLabel.zPosition = 32
        addChild(hintLabel)
    }

    private func updateSeedCardsUI() {
        sunLabel.text = "☀ \(sunCount)"
        for (kind, card) in seedCardNodes {
            let cd = cooldowns[kind] ?? 0
            let affordable = sunCount >= kind.sunCost && cd <= 0
            card.alpha = affordable ? 1.0 : 0.45
            if selectedPlant == kind {
                card.strokeColor = UIColor(red: 1.0, green: 0.88, blue: 0.16, alpha: 1)
                card.lineWidth = 4
            } else {
                card.strokeColor = .white
                card.lineWidth = 2
            }
        }
        shovelButton.strokeColor = shovelActive ? UIColor(red: 1, green: 0.35, blue: 0.35, alpha: 1) : .white
        shovelButton.lineWidth = shovelActive ? 4 : 2
    }

    private func showFloatingMessage(_ text: String, at point: CGPoint, color: UIColor) {
        let lbl = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        lbl.text = text
        lbl.fontSize = 18
        lbl.fontColor = color
        lbl.position = point
        lbl.zPosition = 60
        addChild(lbl)
        lbl.run(.sequence([
            .group([.moveBy(x: 0, y: 34, duration: 0.9), .fadeOut(withDuration: 0.9)]),
            .removeFromParent()
        ]))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let hitNodes = nodes(at: loc)

        if hitNodes.contains(where: { $0.name == "menuButton" }) {
            let menu = MainMenuScene(size: size)
            menu.scaleMode = .aspectFill
            view?.presentScene(menu, transition: .fade(withDuration: 0.3))
            return
        }

        if isGameOver {
            let fresh = GameScene(size: size)
            fresh.scaleMode = .aspectFill
            view?.presentScene(fresh, transition: .fade(withDuration: 0.3))
            return
        }

        // Collect sun tokens first
        for (idx, sun) in suns.enumerated().reversed() {
            if sun.node.contains(loc) || sun.node.position.distance(to: loc) < 36 {
                sunCount += sun.amount
                sun.node.removeFromParent()
                suns.remove(at: idx)
                updateSeedCardsUI()
                return
            }
        }

        // Shovel toggle
        if hitNodes.contains(where: { $0.name == "shovelButton" }) {
            shovelActive.toggle()
            selectedPlant = nil
            updateSeedCardsUI()
            return
        }

        // Seed card selection
        for kind in PlantKind.baseSeedBank {
            if hitNodes.contains(where: { $0.name == "seed_\(kind.rawValue)" }) {
                let cd = cooldowns[kind] ?? 0
                if sunCount >= kind.sunCost && cd <= 0 {
                    selectedPlant = (selectedPlant == kind) ? nil : kind
                    shovelActive = false
                    updateSeedCardsUI()
                }
                return
            }
        }

        // Lawn tile interaction
        guard let (row, col) = tileAt(point: loc) else { return }

        if shovelActive {
            if let idx = plants.firstIndex(where: { $0.row == row && $0.col == col }) {
                plants[idx].node.removeFromParent()
                plants.remove(at: idx)
            }
            shovelActive = false
            updateSeedCardsUI()
            return
        }

        guard let plantToPlace = selectedPlant else { return }
        guard sunCount >= plantToPlace.sunCost, (cooldowns[plantToPlace] ?? 0) <= 0 else { return }

        if let existing = plants.first(where: { $0.row == row && $0.col == col }) {
            if let fused = FusionRegistry.fuse(existing: existing.kind, incoming: plantToPlace) {
                sunCount -= plantToPlace.sunCost
                cooldowns[plantToPlace] = plantToPlace.cooldown
                existing.kind = fused
                existing.hp = fused.maxHP
                existing.refreshAppearance()
                showFloatingMessage("FUSED: \(fused.displayName)!", at: existing.node.position, color: .yellow)
                selectedPlant = nil
                updateSeedCardsUI()
            } else {
                showFloatingMessage("Cannot fuse!", at: existing.node.position, color: .orange)
            }
            return
        }

        // Place new plant
        sunCount -= plantToPlace.sunCost
        cooldowns[plantToPlace] = plantToPlace.cooldown
        let pos = centerOfTile(row: row, col: col)

        if plantToPlace == .cherryBomb {
            triggerExplosion(at: pos, radius: 170)
            selectedPlant = nil
            updateSeedCardsUI()
            return
        }

        let entity = PlantEntity(row: row, col: col, kind: plantToPlace, position: pos, tileSize: tileSize)
        addChild(entity.node)
        plants.append(entity)
        selectedPlant = nil
        updateSeedCardsUI()
    }

    private func triggerExplosion(at center: CGPoint, radius: CGFloat) {
        let boom = SKShapeNode(circleOfRadius: radius)
        boom.fillColor = UIColor(red: 1, green: 0.45, blue: 0.12, alpha: 0.55)
        boom.strokeColor = .yellow
        boom.lineWidth = 4
        boom.position = center
        boom.zPosition = 45
        addChild(boom)
        boom.run(.sequence([.fadeOut(withDuration: 0.4), .removeFromParent()]))

        for idx in zombies.indices.reversed() {
            if zombies[idx].node.position.distance(to: center) <= radius {
                zombies[idx].hp -= 1800
                if zombies[idx].hp <= 0 {
                    zombies[idx].node.removeFromParent()
                    zombies.remove(at: idx)
                    zombiesDefeated += 1
                }
            }
        }
        waveLabel.text = "Zombies: \(zombiesDefeated)/\(totalWaveZombies)"
    }

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }
        let dt = min(0.05, currentTime - lastUpdateTime)
        lastUpdateTime = currentTime
        if isGameOver { return }

        updateCooldowns(dt: dt)
        updateSkySun(dt: dt)
        updateSpawning(dt: dt)
        updatePlants(dt: dt)
        updateProjectiles(dt: dt)
        updateZombies(dt: dt)
        updateSuns(dt: dt)
        checkVictoryOrDefeat()
    }

    private func updateCooldowns(dt: TimeInterval) {
        var changed = false
        for (kind, value) in cooldowns {
            let next = value - dt
            if next <= 0 {
                cooldowns.removeValue(forKey: kind)
                changed = true
            } else {
                cooldowns[kind] = next
            }
        }
        if changed { updateSeedCardsUI() }
    }

    private func updateSkySun(dt: TimeInterval) {
        skySunTimer -= dt
        if skySunTimer <= 0 {
            skySunTimer = 8.0
            let x = CGFloat.random(in: (gridOrigin.x + 40)...(gridOrigin.x + tileSize.width * CGFloat(cols) - 40))
            let targetY = CGFloat.random(in: 120...420)
            let token = SunEntity(amount: 25, start: CGPoint(x: x, y: size.height - 90), targetY: targetY)
            addChild(token.node)
            suns.append(token)
        }
    }

    private func updateSpawning(dt: TimeInterval) {
        guard zombiesSpawned < totalWaveZombies else { return }
        waveSpawnTimer -= dt
        if waveSpawnTimer <= 0 {
            let row = Int.random(in: 0..<rows)
            let kind: ZombieKind
            if zombiesSpawned > 14 && Int.random(in: 0..<3) == 0 {
                kind = .buckethead
            } else if zombiesSpawned > 6 && Int.random(in: 0..<2) == 0 {
                kind = .conehead
            } else {
                kind = .regular
            }
            let pos = CGPoint(x: size.width + 20, y: centerOfTile(row: row, col: 0).y)
            let zombie = ZombieEntity(row: row, kind: kind, position: pos)
            addChild(zombie.node)
            zombies.append(zombie)
            zombiesSpawned += 1
            waveSpawnTimer = max(2.2, 6.2 - Double(zombiesSpawned) * 0.16)
        }
    }

    private func updatePlants(dt: TimeInterval) {
        for plant in plants {
            if let prodInterval = plant.kind.sunProductionInterval {
                plant.sunTimer += dt
                if plant.sunTimer >= prodInterval {
                    plant.sunTimer = 0
                    let start = plant.node.position
                    let token = SunEntity(
                        amount: plant.kind.sunProductionAmount,
                        start: start,
                        targetY: start.y - 16
                    )
                    addChild(token.node)
                    suns.append(token)
                }
            }

            if let fireInterval = plant.kind.fireInterval {
                let hasZombieInLane = zombies.contains { $0.row == plant.row && $0.node.position.x > plant.node.position.x }
                if hasZombieInLane {
                    plant.fireTimer += dt
                    if plant.fireTimer >= fireInterval {
                        plant.fireTimer = 0
                        spawnVolley(from: plant)
                    }
                }
            }
        }
    }

    private func spawnVolley(from plant: PlantEntity) {
        let pKind: ProjectileKind
        switch plant.kind {
        case .snowPea, .frostRepeater: pKind = .frozen
        case .sunPeashooter: pKind = .sunPea
        case .flamePea: pKind = .flame
        default: pKind = .normal
        }

        let count = plant.kind.shotsPerVolley
        for idx in 0..<count {
            let offset = CGFloat(idx) * 18
            let proj = ProjectileEntity(
                row: plant.row,
                kind: pKind,
                position: CGPoint(x: plant.node.position.x + 26 + offset, y: plant.node.position.y + 8)
            )
            addChild(proj.node)
            projectiles.append(proj)
        }
    }

    private func updateProjectiles(dt: TimeInterval) {
        for idx in projectiles.indices.reversed() {
            let proj = projectiles[idx]
            proj.node.position.x += proj.speed * CGFloat(dt)

            if proj.node.position.x > size.width + 40 {
                proj.node.removeFromParent()
                projectiles.remove(at: idx)
                continue
            }

            if let zIdx = zombies.firstIndex(where: {
                $0.row == proj.row && abs($0.node.position.x - proj.node.position.x) < 28
            }) {
                let zombie = zombies[zIdx]
                zombie.hp -= proj.kind.damage
                if proj.kind == .frozen {
                    zombie.slowTimer = 3.5
                }
                zombie.updateVisuals()
                proj.node.removeFromParent()
                projectiles.remove(at: idx)

                if zombie.hp <= 0 {
                    zombie.node.removeFromParent()
                    zombies.remove(at: zIdx)
                    zombiesDefeated += 1
                    waveLabel.text = "Zombies: \(zombiesDefeated)/\(totalWaveZombies)"
                }
            }
        }
    }

    private func updateZombies(dt: TimeInterval) {
        for zIdx in zombies.indices.reversed() {
            let zombie = zombies[zIdx]
            if zombie.slowTimer > 0 {
                zombie.slowTimer = max(0, zombie.slowTimer - dt)
                if zombie.slowTimer == 0 {
                    zombie.updateVisuals()
                }
            }

            if let pIdx = plants.firstIndex(where: {
                $0.row == zombie.row && abs($0.node.position.x - zombie.node.position.x) < 36
            }) {
                let plant = plants[pIdx]
                if plant.kind == .potatoMine {
                    triggerExplosion(at: plant.node.position, radius: 95)
                    plant.node.removeFromParent()
                    plants.remove(at: pIdx)
                    continue
                }
                if plant.kind == .chomper {
                    zombie.node.removeFromParent()
                    zombies.remove(at: zIdx)
                    zombiesDefeated += 1
                    waveLabel.text = "Zombies: \(zombiesDefeated)/\(totalWaveZombies)"
                    continue
                }

                plant.hp -= zombie.kind.damagePerSecond * CGFloat(dt)
                plant.updateHPBar()
                if plant.hp <= 0 {
                    if plant.kind == .explodeONut {
                        triggerExplosion(at: plant.node.position, radius: 170)
                    }
                    plant.node.removeFromParent()
                    plants.remove(at: pIdx)
                }
            } else {
                let speedMultiplier: CGFloat = zombie.slowTimer > 0 ? 0.5 : 1.0
                zombie.node.position.x -= zombie.kind.speed * speedMultiplier * CGFloat(dt)
            }

            if zombie.node.position.x < gridOrigin.x - 10 {
                if let mower = lawnmowers[zombie.row] {
                    lawnmowers.removeValue(forKey: zombie.row)
                    mower.run(.sequence([
                        .moveTo(x: size.width + 60, duration: 1.1),
                        .removeFromParent()
                    ]))
                    for rIdx in zombies.indices.reversed() where zombies[rIdx].row == zombie.row {
                        zombies[rIdx].node.removeFromParent()
                        zombies.remove(at: rIdx)
                        zombiesDefeated += 1
                    }
                    waveLabel.text = "Zombies: \(zombiesDefeated)/\(totalWaveZombies)"
                    break
                } else {
                    endGame(won: false)
                    return
                }
            }
        }
    }

    private func updateSuns(dt: TimeInterval) {
        for idx in suns.indices.reversed() {
            let sun = suns[idx]
            if sun.node.position.y > sun.targetY {
                sun.node.position.y -= 58 * CGFloat(dt)
            }
            sun.lifetime -= dt
            if sun.lifetime <= 0 {
                sun.node.removeFromParent()
                suns.remove(at: idx)
            }
        }
    }

    private func checkVictoryOrDefeat() {
        if zombiesSpawned >= totalWaveZombies && zombies.isEmpty {
            endGame(won: true)
        }
    }

    private func endGame(won: Bool) {
        isGameOver = true
        let banner = SKShapeNode(rectOf: CGSize(width: 560, height: 180), cornerRadius: 18)
        banner.fillColor = UIColor(red: 0.14, green: 0.10, blue: 0.08, alpha: 0.95)
        banner.strokeColor = won ? .green : .red
        banner.lineWidth = 4
        banner.position = CGPoint(x: size.width / 2, y: size.height / 2)
        banner.zPosition = 80

        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = won ? "LEVEL COMPLETE!" : "THE ZOMBIES ATE YOUR BRAINS!"
        title.fontSize = won ? 36 : 28
        title.fontColor = won ? .green : .red
        title.position = CGPoint(x: 0, y: 20)
        banner.addChild(title)

        let sub = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        sub.text = "Tap anywhere to play again"
        sub.fontSize = 20
        sub.fontColor = .white
        sub.position = CGPoint(x: 0, y: -32)
        banner.addChild(sub)

        addChild(banner)
    }
}

private extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        hypot(x - other.x, y - other.y)
    }
}
