//
//  ChatRoomViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation
import Observation
import RxSwift

@Observable
final class ChatRoomViewModel {

    // MARK: - UI State

    private(set) var messages: [ChatMessage] = []
    private(set) var isLoading: Bool = false
    private(set) var isSendingFiles: Bool = false
    var messageText: String = ""
    var errorMessage: String? = nil
    var pendingImages: [Data] = []

    let roomId: String
    let opponentId: String
    let opponentNick: String
    let opponentProfileImage: String?

    var myUserId: String  { TokenStorage.shared.userId ?? "" }
    var myNick: String    { TokenStorage.shared.nick   ?? "누군가" }

    // MARK: - Private

    private let sendTrigger = PublishSubject<Void>()
    private let disposeBag = DisposeBag()
    private let sendChatMessageUseCase:  SendChatMessageUseCase
    private let fetchChatHistoryUseCase: FetchChatHistoryUseCase
    private let uploadChatFilesUseCase:  UploadChatFilesUseCase
    private let sendPushUseCase:         SendPushUseCase
    private let localStorage: ChatLocalStorage
    private let socketManager: SocketIOManager

    // MARK: - Init

    init(
        roomId: String,
        opponentId: String,
        opponentNick: String,
        opponentProfileImage: String?,
        sendChatMessageUseCase:  SendChatMessageUseCase,
        fetchChatHistoryUseCase: FetchChatHistoryUseCase,
        uploadChatFilesUseCase:  UploadChatFilesUseCase,
        sendPushUseCase:         SendPushUseCase,
        localStorage: ChatLocalStorage = .shared,
        socketManager: SocketIOManager = .shared
    ) {
        self.roomId                 = roomId
        self.opponentId             = opponentId
        self.opponentNick           = opponentNick
        self.opponentProfileImage   = opponentProfileImage
        self.sendChatMessageUseCase  = sendChatMessageUseCase
        self.fetchChatHistoryUseCase = fetchChatHistoryUseCase
        self.uploadChatFilesUseCase  = uploadChatFilesUseCase
        self.sendPushUseCase         = sendPushUseCase
        self.localStorage           = localStorage
        self.socketManager          = socketManager
        bind()
    }

    // MARK: - Intent

    /// 화면 진입 시 호출: Realm 로드 → 서버 동기화 → 소켓 연결
    func onAppear() {
        loadLocalMessages()
        syncFromServer()
        connectSocket()
    }

    /// 화면 이탈 시 호출: 소켓 해제
    func onDisappear() {
        socketManager.disconnect()
    }

    /// 메시지 전송
    func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        sendTrigger.onNext(())
    }

    /// 선택된 이미지 전송
    func sendPendingImages() {
        guard !pendingImages.isEmpty, !isSendingFiles else { return }
        isSendingFiles = true

        let filesData: [(Data, String, String)] = pendingImages.enumerated().map { index, data in
            let ext = detectImageExtension(data)
            let mimeType = mimeTypeForExtension(ext)
            let fileName = "image_\(index).\(ext)"
            return (data, fileName, mimeType)
        }

        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        let content = trimmed.isEmpty ? ChatConstants.fileOnlyPlaceholder : trimmed
        pendingImages = []
        messageText = ""

        uploadChatFilesUseCase.execute(roomId: roomId, filesData: filesData)
            .do(onSuccess: { paths in
                print("[ChatRoom] ✅ 파일 업로드 성공: \(paths)")
            }, onError: { error in
                print("[ChatRoom] ❌ 파일 업로드 실패: \(error)")
            })
            .flatMap { [weak self] filePaths -> Single<ChatMessage> in
                guard let self else { return .error(NetworkError.invalidRequest) }
                return self.sendChatMessageUseCase.execute(
                    roomId: self.roomId,
                    content: content,
                    files: filePaths
                )
            }
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] message in
                    print("[ChatRoom] ✅ 메시지 전송 성공: \(message.id)")
                    self?.isSendingFiles = false
                    self?.localStorage.saveMessage(message)
                    self?.appendMessageIfNeeded(message)
                    self?.sendPushNotification(body: message.content ?? "")
                },
                onFailure: { [weak self] error in
                    print("[ChatRoom] ❌ 메시지 전송 실패: \(error)")
                    self?.isSendingFiles = false
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    /// 선택 대기 이미지 삭제
    func removePendingImage(at index: Int) {
        guard pendingImages.indices.contains(index) else { return }
        pendingImages.remove(at: index)
    }

    // MARK: - Image Helpers

    /// Data의 매직 바이트로 확장자 판별
    private func detectImageExtension(_ data: Data) -> String {
        guard data.count >= 4 else { return "jpg" }
        let bytes = [UInt8](data.prefix(4))

        if bytes[0] == 0x89, bytes[1] == 0x50, bytes[2] == 0x4E, bytes[3] == 0x47 {
            return "png"
        } else if bytes[0] == 0x47, bytes[1] == 0x49, bytes[2] == 0x46 {
            return "gif"
        } else {
            return "jpg"
        }
    }

    private func mimeTypeForExtension(_ ext: String) -> String {
        switch ext {
        case "png": return "image/png"
        case "gif": return "image/gif"
        default: return "image/jpeg"
        }
    }

    // MARK: - Private Methods

    /// ① Realm에서 로컬 메시지 로드
    private func loadLocalMessages() {
        messages = localStorage.fetchMessages(roomId: roomId)
    }

    /// ② 서버에서 최신 메시지 동기화
    private func syncFromServer() {
        let lastDate = localStorage.lastMessageDate(roomId: roomId)
        fetchChatHistoryUseCase.execute(roomId: roomId, next: lastDate)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] newMessages in
                    guard let self, !newMessages.isEmpty else { return }
                    self.localStorage.saveMessages(newMessages)
                    // Realm에서 다시 전체 조회 (정렬 보장)
                    self.messages = self.localStorage.fetchMessages(roomId: self.roomId)
                },
                onFailure: { [weak self] error in
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    /// ③ 소켓 연결 + 수신 메시지 처리
    private func connectSocket() {
        socketManager.connect(roomId: roomId)

        socketManager.receivedMessage
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] message in
                guard let self else { return }
                // 내가 보낸 메시지는 sendTrigger에서 이미 처리됨 → 중복 방지
                guard message.sender.id != self.myUserId else { return }
                self.localStorage.saveMessage(message)
                self.appendMessageIfNeeded(message)
            })
            .disposed(by: disposeBag)
    }

    /// 중복 없이 메시지 추가
    private func appendMessageIfNeeded(_ message: ChatMessage) {
        guard !messages.contains(where: { $0.id == message.id }) else { return }
        messages.append(message)
    }

    // MARK: - Bind

    private func bind() {
        sendTrigger
            .compactMap { [weak self] _ -> String? in
                guard let self else { return nil }
                let text = self.messageText.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return nil }
                self.messageText = ""
                return text
            }
            .flatMapLatest { [weak self] text -> Observable<Event<ChatMessage>> in
                guard let self else { return .empty() }
                return self.sendChatMessageUseCase
                    .execute(roomId: self.roomId, content: text, files: nil)
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                switch event {
                case .next(let message):
                    self.localStorage.saveMessage(message)
                    self.appendMessageIfNeeded(message)
                    self.sendPushNotification(body: message.content ?? "")
                case .error(let error):
                    self.errorMessage = error.localizedDescription
                default:
                    break
                }
            })
            .disposed(by: disposeBag)
    }

    // MARK: - Push

    /// 메시지 전송 후 상대방에게 푸시 알림 발송 (fire-and-forget)
    private func sendPushNotification(body: String) {
        print("[Push] 📤 전송 시도 → opponentId: '\(opponentId)', myNick: '\(myNick)', roomId: '\(roomId)'")
        sendPushUseCase.execute(
            userId: opponentId,
            title: myNick,
            subtitle: nil,
            body: body.isEmpty ? "파일을 보냈습니다." : body,
            chatRoomId: roomId
        )
        .subscribe(
            onSuccess: { _ in print("[Push] ✅ 푸시 전송 성공") },
            onFailure: { error in print("[Push] ⚠️ 푸시 전송 실패 (무시): \(error)") }
        )
        .disposed(by: disposeBag)
    }
}
