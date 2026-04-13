//
//  PostDetailViewModel.swift
//  ActNow
//

import Foundation
import RxSwift
import RxCocoa

@Observable
final class PostDetailViewModel {

    // MARK: - UI State (Post)

    private(set) var post: PostDetail?
    private(set) var isLoading     = false
    private(set) var isSubmitting  = false
    private(set) var isDeleting    = false
    private(set) var isDeleted     = false
    private(set) var currentUserId: String?
    var errorMessage: String?

    // MARK: - UI State (Comment Input)

    var commentText: String = ""
    private(set) var replyingTo: PostComment?        // nil = 일반 댓글
    private(set) var editingCommentId: String?       // nil = 작성 모드

    // MARK: - Computed

    var isEditing: Bool  { editingCommentId != nil }
    var isReplying: Bool { replyingTo != nil }
    var canSubmit: Bool  { !commentText.trimmingCharacters(in: .whitespaces).isEmpty && !isSubmitting }
    var isMyPost:  Bool  { post?.creator.id == currentUserId && currentUserId != nil }

    func isMyComment(creatorId: String) -> Bool { creatorId == currentUserId }

    // MARK: - Private

    private let postId: String

    private let fetchTrigger      = PublishSubject<Void>()
    private let submitTrigger     = PublishSubject<Void>()
    private let deleteTrigger     = PublishSubject<String>()  // commentId
    private let deletePostTrigger = PublishSubject<Void>()
    private let likeToggleTrigger = PublishSubject<(String, Bool)>()
    private let disposeBag    = DisposeBag()

    private let fetchPostDetailUseCase: FetchPostDetailUseCase
    private let createCommentUseCase:   CreateCommentUseCase
    private let updateCommentUseCase:   UpdateCommentUseCase
    private let deleteCommentUseCase:   DeleteCommentUseCase
    private let fetchMyProfileUseCase:  FetchMyProfileUseCase
    private let togglePostLikeUseCase:  TogglePostLikeUseCase
    private let deletePostUseCase:      DeletePostUseCase

    init(
        postId: String,
        fetchPostDetailUseCase: FetchPostDetailUseCase,
        createCommentUseCase:   CreateCommentUseCase,
        updateCommentUseCase:   UpdateCommentUseCase,
        deleteCommentUseCase:   DeleteCommentUseCase,
        fetchMyProfileUseCase:  FetchMyProfileUseCase,
        togglePostLikeUseCase:  TogglePostLikeUseCase,
        deletePostUseCase:      DeletePostUseCase
    ) {
        self.postId                 = postId
        self.fetchPostDetailUseCase = fetchPostDetailUseCase
        self.createCommentUseCase   = createCommentUseCase
        self.updateCommentUseCase   = updateCommentUseCase
        self.deleteCommentUseCase   = deleteCommentUseCase
        self.fetchMyProfileUseCase  = fetchMyProfileUseCase
        self.togglePostLikeUseCase  = togglePostLikeUseCase
        self.deletePostUseCase      = deletePostUseCase
        bind()
    }

    // MARK: - Intent (Post)

    func onAppear() {
        fetchTrigger.onNext(())
        fetchCurrentUser()
    }

    // MARK: - Intent (Like)

    func toggleLike() {
        guard var current = post else { return }
        // 낙관적 UI: 즉시 토글
        current.isLike.toggle()
        current.likeCount += current.isLike ? 1 : -1
        post = current
        likeToggleTrigger.onNext((postId, current.isLike))
    }

    // MARK: - Intent (Comment Input)

    func startReply(to comment: PostComment) {
        replyingTo       = comment
        editingCommentId = nil
        commentText      = ""
    }

    func startEdit(commentId: String, currentContent: String) {
        editingCommentId = commentId
        replyingTo       = nil
        commentText      = currentContent
    }

    func cancelInput() {
        replyingTo       = nil
        editingCommentId = nil
        commentText      = ""
    }

    func submitComment() {
        guard canSubmit else { return }
        submitTrigger.onNext(())
    }

    func deletePost() {
        deletePostTrigger.onNext(())
    }

    func deleteComment(commentId: String) {
        // 옵티미스틱: 즉시 로컬에서 제거
        if let current = post {
            post = current.removingComment(id: commentId)
        }
        deleteTrigger.onNext(commentId)
    }

    // MARK: - Private

    private func fetchCurrentUser() {
        fetchMyProfileUseCase.execute()
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] user in self?.currentUserId = user.id },
                onFailure: { _ in }
            )
            .disposed(by: disposeBag)
    }

    private func bind() {
        bindFetch()
        bindSubmit()
        bindDelete()
        bindDeletePost()
        bindLikeToggle()
        bindLikeNotification()
    }

    // MARK: Fetch

    private func bindFetch() {
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<PostDetail> in
                guard let self else { return .empty() }
                return fetchPostDetailUseCase.execute(postId: postId)
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        self?.isLoading = false
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] post in
                self?.post = post
                self?.isLoading = false
            })
            .disposed(by: disposeBag)
    }

    // MARK: Submit (Create / Update)

    private func bindSubmit() {
        submitTrigger
            .observe(on: MainScheduler.instance)
            .do(onNext: { [weak self] in self?.isSubmitting = true })
            .flatMap { [weak self] _ -> Observable<PostDetail> in
                guard let self else { return .empty() }

                let text = commentText.trimmingCharacters(in: .whitespaces)

                let commentOp: Single<Comment>
                if let editId = editingCommentId {
                    commentOp = updateCommentUseCase.execute(
                        postId: postId, commentId: editId, content: text
                    )
                } else {
                    commentOp = createCommentUseCase.execute(
                        postId: postId, content: text, parentCommentId: replyingTo?.id
                    )
                }

                return commentOp
                    .asObservable()
                    .flatMap { [weak self] _ -> Observable<PostDetail> in
                        guard let self else { return .empty() }
                        return fetchPostDetailUseCase.execute(postId: postId).asObservable()
                    }
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        self?.isSubmitting = false
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] post in
                self?.post = post
                self?.cancelInput()
                self?.isSubmitting = false
            })
            .disposed(by: disposeBag)
    }

    // MARK: Like Toggle

    private func bindLikeToggle() {
        likeToggleTrigger
            .flatMapLatest { [weak self] postId, likeStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.togglePostLikeUseCase
                    .execute(postId: postId, likeStatus: likeStatus)
                    .map { (postId, $0) }
                    .asObservable()
                    .catch { [weak self] error in
                        print("❤️ [Like 토글 실패] \(error)")
                        // 실패 시 되돌리기
                        DispatchQueue.main.async {
                            guard var current = self?.post else { return }
                            current.isLike.toggle()
                            current.likeCount += current.isLike ? 1 : -1
                            self?.post = current
                        }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] postId, isLike in
                // 다른 화면 동기화를 위한 Notification
                let likeCount = self?.post?.likeCount ?? 0
                NotificationCenter.default.post(
                    name: .postLikeDidChange,
                    object: self,
                    userInfo: ["postId": postId, "isLike": isLike, "likeCount": likeCount]
                )
            })
            .disposed(by: disposeBag)
    }

    private func bindLikeNotification() {
        NotificationCenter.default.rx
            .notification(.postLikeDidChange)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] notification in
                guard let self,
                      notification.object as AnyObject !== self,  // 자기 자신이 보낸 알림 무시
                      let postId = notification.userInfo?["postId"] as? String,
                      postId == self.postId,
                      let isLike = notification.userInfo?["isLike"] as? Bool,
                      let likeCount = notification.userInfo?["likeCount"] as? Int,
                      var current = self.post
                else { return }
                current.isLike = isLike
                current.likeCount = likeCount
                self.post = current
            })
            .disposed(by: disposeBag)
    }

    // MARK: Delete Post

    private func bindDeletePost() {
        deletePostTrigger
            .do(onNext: { [weak self] in self?.isDeleting = true })
            .flatMapLatest { [weak self] _ -> Observable<Void> in
                guard let self else { return .empty() }
                return self.deletePostUseCase.execute(postId: self.postId)
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        self?.isDeleting = false
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in
                guard let self else { return }
                isDeleting = false
                isDeleted  = true
                NotificationCenter.default.post(
                    name: .postDidDelete,
                    object: nil,
                    userInfo: ["postId": self.postId]
                )
            })
            .disposed(by: disposeBag)
    }

    // MARK: Delete Comment

    private func bindDelete() {
        deleteTrigger
            .flatMap { [weak self] commentId -> Observable<Void> in
                guard let self else { return .empty() }
                return deleteCommentUseCase.execute(postId: postId, commentId: commentId)
                    .asObservable()
                    .catch { [weak self] error in
                        // 실패 시 서버 상태로 조용히 복구
                        self?.errorMessage = error.localizedDescription
                        guard let self else { return .empty() }
                        self.fetchPostDetailUseCase.execute(postId: self.postId)
                            .observe(on: MainScheduler.instance)
                            .subscribe(onSuccess: { [weak self] post in self?.post = post },
                                       onFailure: { _ in })
                            .disposed(by: self.disposeBag)
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe()
            .disposed(by: disposeBag)
    }
}
