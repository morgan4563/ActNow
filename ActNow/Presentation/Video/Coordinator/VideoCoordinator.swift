//
//  VideoCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

// MARK: - Coordinator

@Observable
final class VideoCoordinator {
    var path = NavigationPath()
    let videoShortsViewModel: VideoShortsViewModel

    init() {
        videoShortsViewModel = AppDIContainer.shared.makeVideoShortsViewModel()
    }
}

// MARK: - CoordinatorView

struct VideoCoordinatorView: View {

    @State private var coordinator = VideoCoordinator()

    var body: some View {
        GeometryReader { geo in
            NavigationStack(path: $coordinator.path) {
                VideoShortsView(
                    viewModel: coordinator.videoShortsViewModel,
                    availableHeight: geo.size.height
                )
            }
        }
        .environment(coordinator)
    }
}
