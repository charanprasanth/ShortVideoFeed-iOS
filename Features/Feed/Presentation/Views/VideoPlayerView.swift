import SwiftUI
import AVFoundation

/// SwiftUI wrapper around `AVPlayerLayer` for full-screen video playback.
/// Uses `UIViewRepresentable` so the layer fills the view and supports RESIZE_MODE_ZOOM.
struct VideoPlayerView: UIViewRepresentable {

    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()
        view.playerLayer.player       = player
        view.playerLayer.videoGravity = .resizeAspectFill
        view.backgroundColor          = .black
        return view
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {
        uiView.playerLayer.player = player
    }
}

// MARK: - PlayerUIView

final class PlayerUIView: UIView {

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }
}
