package tetris_ios

import objc.lang.*
import tetris.{GameSession, GameAction}
import tetris_ios.foundation.{UIView, CGRect}

@ObjC
public class TetrisUIView <: UIView {
    public init() {
        this(CGRect())
    }

    @ForeignName["initWithFrame:"]
    public init(frame: CGRect) {
        this(frame, GameSession())
    }

    private TetrisUIView(frame: CGRect, private let session: GameSession, ) {
        super(frame)
    }
}
