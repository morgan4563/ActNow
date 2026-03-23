//
//  SocketIOManager.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation
import SocketIO
import RxSwift

/// Socket.IO 기반 실시간 채팅 매니저
/// - 채팅방 진입 시 connect, 퇴장 시 disconnect
/// - "chat" 이벤트로 메시지 수신
final class SocketIOManager {

    static let shared = SocketIOManager()

    private var manager: SocketManager?
    private var socket: SocketIOClient?

    /// 소켓으로 수신된 메시지를 전달하는 스트림
    let receivedMessage = PublishSubject<ChatMessage>()

    private init() {}

    // MARK: - Connect

    /// 채팅방 소켓 연결
    /// - Parameter roomId: 채팅방 ID
    func connect(roomId: String) {
        disconnect()

        let url = URL(string: BaseURL.activityURL)!
        let namespace = "/chats-\(roomId)"

        manager = SocketManager(
            socketURL: url,
            config: [
                .log(false),
                .forceWebsockets(true),
                .extraHeaders([
                    APIConstants.Header.sesacKey: SecretKey.SecretAPIKey,
                    APIConstants.Header.authorization: TokenStorage.shared.accessToken ?? ""
                ])
            ]
        )

        socket = manager?.socket(forNamespace: namespace)

        setupEventHandlers()
        socket?.connect()
    }

    // MARK: - Disconnect

    /// 소켓 연결 해제
    func disconnect() {
        socket?.disconnect()
        socket?.removeAllHandlers()
        socket = nil
        manager?.disconnect()
        manager = nil
    }

    // MARK: - Private

    private func setupEventHandlers() {
        // 연결 성공
        socket?.on(clientEvent: .connect) { _, _ in }

        // 연결 해제
        socket?.on(clientEvent: .disconnect) { _, _ in }

        // 에러 수신
        socket?.on(clientEvent: .error) { data, _ in
            print("[Socket] error: \(data)")
        }

        // 채팅 메시지 수신
        socket?.on("chat") { [weak self] dataArray, _ in
            guard let self,
                  let data = dataArray.first,
                  let jsonData = self.toJSONData(data) else { return }

            do {
                let dto = try JSONDecoder().decode(ChatMessageResponseDTO.self, from: jsonData)
                let message = dto.toDomain()
                self.receivedMessage.onNext(message)
            } catch {
                print("[Socket] decode error: \(error)")
            }
        }
    }

    /// Socket.IO 데이터를 JSON Data로 변환
    private func toJSONData(_ data: Any) -> Data? {
        if let dict = data as? [String: Any] {
            return try? JSONSerialization.data(withJSONObject: dict)
        }
        return nil
    }
}
