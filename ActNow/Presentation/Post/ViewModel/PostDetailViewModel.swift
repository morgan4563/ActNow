//
//  PostDetailViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

@Observable
final class PostDetailViewModel {

    // MARK: - UI State (Post)

    private(set) var post: PostDetail?
    private(set) var isLoading    = false
    private(set) var isSubmitting = false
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

    func isMyComment(creatorId: String) -> Bool { creatorId == currentUserId }

    // MARK: - Private

    private let postId: String

    private let fetchTrigger  = PublishSubject<Void>()
    private let submitTrigger = PublishSubject<Void>()
    private let deleteTrigger = PublishSubject<String>()  // commentId
    private let disposeBag    = DisposeBag()

    private let fetchPostDetailUseCase: FetchPostDetailUseCase
    private let createCommentUseCase:   CreateCommentUseCase
    private let updateCommentUseCase:   UpdateCommentUseCase
    private let deleteCommentUseCase:   DeleteCommentUseCase
    private let userRepository:         UserRepository

    init(
        postId: String,
        fetchPostDetailUseCase: FetchPostDetailUseCase = DefaultFetchPostDetailUseCase(),
        createCommentUseCase:   CreateCommentUseCase   = DefaultCreateCommentUseCase(),
        updateCommentUseCase:   UpdateCommentUseCase   = DefaultUpdateCommentUseCase(),
        deleteCommentUseCase:   DeleteCommentUseCase   = DefaultDeleteCommentUseCase(),
        userRepository:         UserRepository         = DefaultUserRepository()
    ) {
        self.postId                 = postId
        self.fetchPostDetailUseCase = fetchPostDetailUseCase
        self.createCommentUseCase   = createCommentUseCase
        self.updateCommentUseCase   = updateCommentUseCase
        self.deleteCommentUseCase   = deleteCommentUseCase
        self.userRepository         = userRepository
        bind()
    }

    // MARK: - Intent (Post)

    func onAppear() {
        fetchTrigger.onNext(())
        fetchCurrentUser()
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

    func deleteComment(commentId: String) {
        // 옵티미스틱: 즉시 로컬에서 제거
        if let current = post {
            post = current.removingComment(id: commentId)
        }
        deleteTrigger.onNext(commentId)
    }

    // MARK: - Private

    private func fetchCurrentUser() {
        userRepository.fetchMyProfile()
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
    }

    // MARK: Fetch

    private func bindFetch() {
        fetchTrigger
            .observe(on: MainScheduler.instance)
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<PostDetail> in
                guard let self else { return .empty() }
                return fetchPostDetailUseCase.execute(postId: postId)
                    .asObservable()
                    .observe(on: MainScheduler.instance)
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

    // MARK: Delete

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
