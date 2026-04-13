//
//  AppDIContainer.swift
//  ActNow
//
//  Composition Root — 앱 전체 의존성을 한 곳에서 조립.
//  Repository는 싱글턴처럼 재사용하고, UseCase/ViewModel은 매번 새로 생성한다.
//

import Foundation

final class AppDIContainer {

    // MARK: - Shared Instance

    static let shared = AppDIContainer()
    private init() {}

    // MARK: - Repository (앱 생명주기 동안 재사용)

    private let activityRepository:  ActivityRepository  = DefaultActivityRepository()
    private let authRepository:       AuthRepository      = DefaultAuthRepository()
    private let bannerRepository:     BannerRepository    = DefaultBannerRepository()
    private let chatRepository:       ChatRepository      = DefaultChatRepository()
    private let commentRepository:    CommentRepository   = DefaultCommentRepository()
    private let orderRepository:      OrderRepository     = DefaultOrderRepository()
    private let paymentRepository:    PaymentRepository   = DefaultPaymentRepository()
    private let postRepository:       PostRepository      = DefaultPostRepository()
    private let pushRepository:       PushRepository      = DefaultPushRepository()
    private let reviewRepository:     ReviewRepository    = DefaultReviewRepository()
    private let userRepository:       UserRepository      = DefaultUserRepository()
    private let videoRepository:      VideoRepository     = DefaultVideoRepository()

    // MARK: - UseCase Factories (필요 시 재사용 가능하도록 lazy 적용)

    private func makeToggleActivityKeepUseCase() -> ToggleActivityKeepUseCase {
        DefaultToggleActivityKeepUseCase(activityRepository: activityRepository)
    }
    private func makeFetchMyKeepListUseCase() -> FetchMyKeepListUseCase {
        DefaultFetchMyKeepListUseCase(activityRepository: activityRepository)
    }
    private func makeFetchActivityListUseCase() -> FetchActivityListUseCase {
        DefaultFetchActivityListUseCase(activityRepository: activityRepository)
    }
    private func makeFetchActivityDetailUseCase() -> FetchActivityDetailUseCase {
        DefaultFetchActivityDetailUseCase(activityRepository: activityRepository)
    }
    private func makeFetchNewActivityListUseCase() -> FetchNewActivityListUseCase {
        DefaultFetchNewActivityListUseCase(activityRepository: activityRepository)
    }
    private func makeFetchBannerListUseCase() -> FetchBannerListUseCase {
        DefaultFetchBannerListUseCase(bannerRepository: bannerRepository)
    }
    private func makeCreateCommentUseCase() -> CreateCommentUseCase {
        DefaultCreateCommentUseCase(commentRepository: commentRepository)
    }
    private func makeUpdateCommentUseCase() -> UpdateCommentUseCase {
        DefaultUpdateCommentUseCase(commentRepository: commentRepository)
    }
    private func makeDeleteCommentUseCase() -> DeleteCommentUseCase {
        DefaultDeleteCommentUseCase(commentRepository: commentRepository)
    }
    private func makeCreateOrderUseCase() -> CreateOrderUseCase {
        DefaultCreateOrderUseCase(orderRepository: orderRepository)
    }
    private func makeValidatePaymentUseCase() -> ValidatePaymentUseCase {
        DefaultValidatePaymentUseCase(paymentRepository: paymentRepository)
    }
    private func makeCreatePostUseCase() -> CreatePostUseCase {
        DefaultCreatePostUseCase(postRepository: postRepository)
    }
    private func makeUpdatePostUseCase() -> UpdatePostUseCase {
        DefaultUpdatePostUseCase(postRepository: postRepository)
    }
    private func makeDeletePostUseCase() -> DeletePostUseCase {
        DefaultDeletePostUseCase(postRepository: postRepository)
    }
    private func makeUploadPostFilesUseCase() -> UploadPostFilesUseCase {
        DefaultUploadPostFilesUseCase(postRepository: postRepository)
    }
    private func makeTogglePostLikeUseCase() -> TogglePostLikeUseCase {
        DefaultTogglePostLikeUseCase(postRepository: postRepository)
    }
    private func makeFetchPostListUseCase() -> FetchPostListUseCase {
        DefaultFetchPostListUseCase(postRepository: postRepository)
    }
    private func makeFetchPostDetailUseCase() -> FetchPostDetailUseCase {
        DefaultFetchPostDetailUseCase(postRepository: postRepository)
    }
    private func makeSearchActivitiesUseCase() -> SearchActivitiesUseCase {
        DefaultSearchActivitiesUseCase(activityRepository: activityRepository)
    }
    private func makeSearchPostsUseCase() -> SearchPostsUseCase {
        DefaultSearchPostsUseCase(postRepository: postRepository)
    }
    private func makeFetchMyProfileUseCase() -> FetchMyProfileUseCase {
        DefaultFetchMyProfileUseCase(userRepository: userRepository)
    }
    private func makeUploadProfileImageUseCase() -> UploadProfileImageUseCase {
        DefaultUploadProfileImageUseCase(userRepository: userRepository)
    }
    private func makeUpdateNicknameUseCase() -> UpdateNicknameUseCase {
        DefaultUpdateNicknameUseCase(userRepository: userRepository)
    }
    private func makeFetchOrderListUseCase() -> FetchOrderListUseCase {
        DefaultFetchOrderListUseCase(orderRepository: orderRepository)
    }
    private func makeCreateChatRoomUseCase() -> CreateChatRoomUseCase {
        DefaultCreateChatRoomUseCase(chatRepository: chatRepository)
    }
    private func makeFetchChatRoomListUseCase() -> FetchChatRoomListUseCase {
        DefaultFetchChatRoomListUseCase(chatRepository: chatRepository)
    }
    private func makeSendChatMessageUseCase() -> SendChatMessageUseCase {
        DefaultSendChatMessageUseCase(chatRepository: chatRepository)
    }
    private func makeFetchVideoListUseCase() -> FetchVideoListUseCase {
        DefaultFetchVideoListUseCase(videoRepository: videoRepository)
    }
    private func makeFetchStreamUrlUseCase() -> FetchStreamUrlUseCase {
        DefaultFetchStreamUrlUseCase(videoRepository: videoRepository)
    }
    private func makeToggleVideoLikeUseCase() -> ToggleVideoLikeUseCase {
        DefaultToggleVideoLikeUseCase(videoRepository: videoRepository)
    }

    // MARK: - ViewModel Factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            fetchNewActivityListUseCase: makeFetchNewActivityListUseCase(),
            fetchPostListUseCase:        makeFetchPostListUseCase(),
            togglePostLikeUseCase:       makeTogglePostLikeUseCase()
        )
    }

    func makeVideoShortsViewModel() -> VideoShortsViewModel {
        VideoShortsViewModel(
            fetchVideoListUseCase:  makeFetchVideoListUseCase(),
            fetchStreamUrlUseCase:  makeFetchStreamUrlUseCase(),
            toggleVideoLikeUseCase: makeToggleVideoLikeUseCase()
        )
    }

    func makeChatListViewModel() -> ChatListViewModel {
        ChatListViewModel(fetchChatRoomListUseCase: makeFetchChatRoomListUseCase())
    }

    func makeKeepViewModel() -> KeepViewModel {
        KeepViewModel(
            fetchMyKeepListUseCase:    makeFetchMyKeepListUseCase(),
            toggleActivityKeepUseCase: makeToggleActivityKeepUseCase(),
            fetchMyLikedPostsUseCase:  DefaultFetchMyLikedPostsUseCase(postRepository: postRepository),
            togglePostLikeUseCase:     makeTogglePostLikeUseCase()
        )
    }

    private func makeFetchReviewDetailUseCase() -> FetchReviewDetailUseCase {
        DefaultFetchReviewDetailUseCase(reviewRepository: reviewRepository)
    }

    func makeProfileViewModel() -> ProfileViewModel {
        ProfileViewModel(
            fetchMyProfileUseCase:     makeFetchMyProfileUseCase(),
            fetchOrderListUseCase:     makeFetchOrderListUseCase(),
            fetchReviewDetailUseCase:  makeFetchReviewDetailUseCase(),
            uploadProfileImageUseCase: makeUploadProfileImageUseCase(),
            updateNicknameUseCase:     makeUpdateNicknameUseCase()
        )
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(logoutUseCase: DefaultLogoutUseCase(userRepository: userRepository))
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(
            searchActivitiesUseCase: makeSearchActivitiesUseCase(),
            searchPostsUseCase:      makeSearchPostsUseCase()
        )
    }

    func makeActivityListViewModel(country: Country, category: ActivityCategory?) -> ActivityListViewModel {
        ActivityListViewModel(
            country:                    country,
            category:                   category,
            fetchActivityListUseCase:   makeFetchActivityListUseCase(),
            fetchBannerListUseCase:     makeFetchBannerListUseCase(),
            fetchActivityDetailUseCase: makeFetchActivityDetailUseCase(),
            toggleActivityKeepUseCase:  makeToggleActivityKeepUseCase()
        )
    }

    func makeActivityDetailViewModel(activityId: String) -> ActivityDetailViewModel {
        ActivityDetailViewModel(
            activityId:                activityId,
            fetchDetailUseCase:        makeFetchActivityDetailUseCase(),
            toggleActivityKeepUseCase: makeToggleActivityKeepUseCase(),
            createChatRoomUseCase:     makeCreateChatRoomUseCase(),
            fetchReviewRatingsUseCase: DefaultFetchReviewRatingsUseCase(reviewRepository: reviewRepository)
        )
    }

    func makePostListViewModel() -> PostListViewModel {
        PostListViewModel(
            fetchPostListUseCase:  makeFetchPostListUseCase(),
            togglePostLikeUseCase: makeTogglePostLikeUseCase()
        )
    }

    func makePostDetailViewModel(postId: String) -> PostDetailViewModel {
        PostDetailViewModel(
            postId:                 postId,
            fetchPostDetailUseCase: makeFetchPostDetailUseCase(),
            createCommentUseCase:   makeCreateCommentUseCase(),
            updateCommentUseCase:   makeUpdateCommentUseCase(),
            deleteCommentUseCase:   makeDeleteCommentUseCase(),
            fetchMyProfileUseCase:  makeFetchMyProfileUseCase(),
            togglePostLikeUseCase:  makeTogglePostLikeUseCase(),
            deletePostUseCase:      makeDeletePostUseCase()
        )
    }

    func makePostWriteViewModel() -> PostWriteViewModel {
        PostWriteViewModel(
            createPostUseCase:      makeCreatePostUseCase(),
            updatePostUseCase:      makeUpdatePostUseCase(),
            uploadPostFilesUseCase: makeUploadPostFilesUseCase()
        )
    }

    func makePostEditViewModel(post: PostDetail) -> PostWriteViewModel {
        PostWriteViewModel(
            post:                   post,
            createPostUseCase:      makeCreatePostUseCase(),
            updatePostUseCase:      makeUpdatePostUseCase(),
            uploadPostFilesUseCase: makeUploadPostFilesUseCase()
        )
    }

    func makeOrderViewModel(
        activity: ActivityDetail,
        selectedDate: String,
        selectedTime: String
    ) -> OrderViewModel {
        OrderViewModel(
            activity:               activity,
            selectedDate:           selectedDate,
            selectedTime:           selectedTime,
            createOrderUseCase:     makeCreateOrderUseCase(),
            validatePaymentUseCase: makeValidatePaymentUseCase(),
            fetchMyProfileUseCase:  makeFetchMyProfileUseCase()
        )
    }

    func makeReviewListViewModel(activityId: String) -> ReviewListViewModel {
        ReviewListViewModel(
            activityId:                activityId,
            fetchReviewListUseCase:    DefaultFetchReviewListUseCase(reviewRepository: reviewRepository),
            fetchReviewRatingsUseCase: DefaultFetchReviewRatingsUseCase(reviewRepository: reviewRepository)
        )
    }

    private func makeFetchChatHistoryUseCase() -> FetchChatHistoryUseCase {
        DefaultFetchChatHistoryUseCase(chatRepository: chatRepository)
    }
    private func makeUploadChatFilesUseCase() -> UploadChatFilesUseCase {
        DefaultUploadChatFilesUseCase(chatRepository: chatRepository)
    }
    private func makeSendPushUseCase() -> SendPushUseCase {
        DefaultSendPushUseCase(pushRepository: pushRepository)
    }

    func makeChatRoomViewModel(
        roomId: String,
        opponentId: String,
        opponentNick: String,
        opponentProfileImage: String?
    ) -> ChatRoomViewModel {
        ChatRoomViewModel(
            roomId:                  roomId,
            opponentId:              opponentId,
            opponentNick:            opponentNick,
            opponentProfileImage:    opponentProfileImage,
            sendChatMessageUseCase:  makeSendChatMessageUseCase(),
            fetchChatHistoryUseCase: makeFetchChatHistoryUseCase(),
            uploadChatFilesUseCase:  makeUploadChatFilesUseCase(),
            sendPushUseCase:         makeSendPushUseCase(),
            localStorage:            .shared,
            socketManager:           .shared
        )
    }
}
