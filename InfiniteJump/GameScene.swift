import SpriteKit

struct PhysicsCategory {
    static let player: UInt32 = 0x1 << 0
    static let platform: UInt32 = 0x1 << 1
}

class GameScene: SKScene, SKPhysicsContactDelegate {

    var player: SKSpriteNode!
    var lastPlatformY: CGFloat = 150

    override func didMove(to view: SKView) {

        backgroundColor = .black
        
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)

        // PLAYER
        player = SKSpriteNode(color: .green, size: CGSize(width: 40, height: 40))
        player.position = CGPoint(x: frame.midX, y: 400)
        
        player.physicsBody = SKPhysicsBody(rectangleOf: player.size)
        player.physicsBody?.allowsRotation = false
        
        player.physicsBody?.categoryBitMask = PhysicsCategory.player
        player.physicsBody?.collisionBitMask = PhysicsCategory.platform
        player.physicsBody?.contactTestBitMask = PhysicsCategory.platform

        addChild(player)

        // STARTING PLATFORMS
        for _ in 0..<6 {
            spawnPlatform()
        }
    }

    func spawnPlatform() {

        let platform = SKSpriteNode(color: .brown, size: CGSize(width: 120, height: 20))

        let x = CGFloat.random(in: 60...(frame.width - 60))
        let y = lastPlatformY

        platform.position = CGPoint(x: x, y: y)

        platform.physicsBody = SKPhysicsBody(rectangleOf: platform.size)
        platform.physicsBody?.isDynamic = false
        
        platform.physicsBody?.categoryBitMask = PhysicsCategory.platform
        platform.physicsBody?.collisionBitMask = PhysicsCategory.player

        addChild(platform)

        lastPlatformY += CGFloat.random(in: 120...180)
    }

    func didBegin(_ contact: SKPhysicsContact) {

        guard contact.bodyA.node == player || contact.bodyB.node == player else {
            return
        }

        guard let platform = (contact.bodyA.node == player ? contact.bodyB.node : contact.bodyA.node) as? SKSpriteNode else {
            return
        }

        // Only land if falling
        if player.physicsBody!.velocity.dy <= 0 {

            let platformTop = platform.position.y + (platform.frame.height / 2)
            let playerBottom = player.position.y - (player.frame.height / 2)

            // Prevent snapping from below
            if playerBottom >= platformTop - 10 {

                player.position.y = platformTop + (player.frame.height / 2)

                player.physicsBody?.velocity.dy = 0
                player.physicsBody?.applyImpulse(CGVector(dx: 0, dy: 300))
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first {
            let location = touch.location(in: self)
            player.position.x = location.x
        }
    }

    override func update(_ currentTime: TimeInterval) {

        // One-way platform logic
        if player.physicsBody!.velocity.dy > 0 {
            player.physicsBody?.collisionBitMask = 0
        } else {
            player.physicsBody?.collisionBitMask = PhysicsCategory.platform
        }

        // Camera follow (move world, NOT player)
        if player.position.y > frame.midY {

            let diff = player.position.y - frame.midY

            for node in children {
                if node != player {
                    node.position.y -= diff
                }
            }

            lastPlatformY -= diff
        }

        // Spawn new platforms
        if lastPlatformY < player.position.y + frame.height {
            spawnPlatform()
        }

        // Screen wrap (left/right)
        if player.position.x < 0 {
            player.position.x = frame.width
        } else if player.position.x > frame.width {
            player.position.x = 0
        }
    }
}
