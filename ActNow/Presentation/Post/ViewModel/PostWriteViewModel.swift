//
//  PostWriteViewModel.swift
//  ActNow
//

import Foundation
import RxSwift
import PhotosUI
import SwiftUI

@Observable
final class PostWriteViewModel {

    // MARK: - UI State

    var title:            String = ""
    var content:          String = ""
    var selectedCountry:  Country = .korea
    var selectedCategory: ActivityCategory = .experience

    var selectedItems:  [PhotosPickerItem] = []
    private(set) var selectedImages: [UIImage] = []

    private(set) var isSubmitting = false
    private(set) var isSuccess    = false
    var errorMessage: String?

    // MARK: - Computed

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !content.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Private

    private let disposeBag             = DisposeBag()
    private let createPostUseCase:     CreatePostUseCase
    private let updatePostUseCase:     UpdatePostUseCase
    private let uploadPostFilesUseCase: UploadPostFilesUseCase
    private let editingPostId:         String?   // nil = 작성, non-nil = 수정

    var isEditMode: Bool { editingPostId != nil }

    // MARK: - Init

    /// 새 게시글 작성
    init(
        createPostUseCase:     CreatePostUseCase,
        updatePostUseCase:     UpdatePostUseCase,
        uploadPostFilesUseCase: UploadPostFilesUseCase
    ) {
        self.createPostUseCase      = createPostUseCase
        self.updatePostUseCase      = updatePostUseCase
        self.uploadPostFilesUseCase = uploadPostFilesUseCase
        self.editingPostId          = nil
    }

    /// 기존 게시글 수정
    init(
        post: PostDetail,
        createPostUseCase:     CreatePostUseCase,
        updatePostUseCase:     UpdatePostUseCase,
        uploadPostFilesUseCase: UploadPostFilesUseCase
    ) {
        self.createPostUseCase      = createPostUseCase
        self.updatePostUseCase      = updatePostUseCase
        self.uploadPostFilesUseCase = uploadPostFilesUseCase
        self.editingPostId          = post.id
        self.title                  = post.title
        self.content                = post.content
        self.selectedCountry        = Country(rawValue: post.country) ?? .korea
        self.selectedCategory       = ActivityCategory(rawValue: post.category) ?? .experience
    }

    // MARK: - Intent

    func removePhoto(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
        if index < selectedItems.count {
            selectedItems.remove(at: index)
        }
    }

    func onPhotoPickerChanged() {
        Task { @MainActor in
            var images: [UIImage] = []
            for item in selectedItems {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    images.append(image)
                }
            }
            selectedImages = images
        }
    }

    func submit() {
        guard isValid else { return }
        isSubmitting = true
        errorMessage = nil

        if selectedImages.isEmpty {
            savePost(fileURLs: nil)
        } else {
            uploadAndSave()
        }
    }

    // MARK: - Helpers

    private func uploadAndSave() {
        let filesData: [(Data, String, String)] = selectedImages.compactMap { image in
            guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
            return (data, "post_\(UUID().uuidString).jpg", "image/jpeg")
        }

        uploadPostFilesUseCase.execute(filesData: filesData)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] urls in self?.savePost(fileURLs: urls) },
                onFailure: { [weak self] error in
                    self?.isSubmitting = false
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    private func savePost(fileURLs: [String]?) {
        if let postId = editingPostId {
            updatePost(postId: postId, fileURLs: fileURLs)
        } else {
            createPost(fileURLs: fileURLs ?? [])
        }
    }

    private func createPost(fileURLs: [String]) {
        let coord = selectedCountry.coordinate

        createPostUseCase.execute(
            country:    selectedCountry.rawValue,
            category:   selectedCategory.rawValue,
            title:      title.trimmingCharacters(in: .whitespaces),
            content:    content.trimmingCharacters(in: .whitespaces),
            activityId: nil,
            latitude:   coord.latitude,
            longitude:  coord.longitude,
            files:      fileURLs.isEmpty ? nil : fileURLs
        )
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] _ in
                    guard let self else { return }
                    isSubmitting = false
                    isSuccess    = true
                    NotificationCenter.default.post(name: .postDidCreate, object: nil)
                },
                onFailure: { [weak self] error in
                    self?.isSubmitting = false
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    private func updatePost(postId: String, fileURLs: [String]?) {
        let coord = selectedCountry.coordinate

        updatePostUseCase.execute(
            postId:     postId,
            country:    selectedCountry.rawValue,
            category:   selectedCategory.rawValue,
            title:      title.trimmingCharacters(in: .whitespaces),
            content:    content.trimmingCharacters(in: .whitespaces),
            activityId: nil,
            latitude:   coord.latitude,
            longitude:  coord.longitude,
            files:      fileURLs
        )
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] _ in
                    guard let self else { return }
                    isSubmitting = false
                    isSuccess    = true
                    NotificationCenter.default.post(name: .postDidCreate, object: nil) // reload 트리거 공용
                },
                onFailure: { [weak self] error in
                    self?.isSubmitting = false
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }
}
