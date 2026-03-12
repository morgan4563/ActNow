//
//  ChatRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/chats 경로 API 라우터
enum ChatRouter: RouterType {

    /// 채팅방 생성(조회)
    case createRoom(opponentId: String)
    /// 채팅방 목록 조회
    case fetchRoomList
    /// 채팅 보내기
    case sendMessage(roomId: String, body: ChatSendRequestDTO)
    /// 채팅내역 목록 조회
    case fetchHistory(roomId: String, next: String?)
    /// 채팅방 파일 업로드
    case uploadFiles(roomId: String)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .createRoom, .fetchRoomList:
            return "/v1/chats"
        case .sendMessage(let roomId, _):
            return "/v1/chats/\(roomId)"
        case .fetchHistory(let roomId, _):
            return "/v1/chats/\(roomId)"
        case .uploadFiles(let roomId):
            return "/v1/chats/\(roomId)/files"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .createRoom, .sendMessage, .uploadFiles:
            return .post
        case .fetchRoomList, .fetchHistory:
            return .get
        }
    }

    var headers: HTTPHeaders {
        var headers: HTTPHeaders = [
            APIConstants.Header.sesacKey: SecretKey.SecretAPIKey
        ]
        if let accessToken = TokenStorage.shared.accessToken {
            headers.add(name: APIConstants.Header.authorization, value: accessToken)
        }
        return headers
    }

    var parameters: (any Encodable)? {
        switch self {
        case .createRoom(let opponentId):
            return ChatRoomCreateRequestDTO(opponent_id: opponentId)
        case .sendMessage(_, let body):
            return body
        default:
            return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .fetchHistory(_, let next):
            guard let next else { return nil }
            return [URLQueryItem(name: "next", value: next)]
        default:
            return nil
        }
    }
}
