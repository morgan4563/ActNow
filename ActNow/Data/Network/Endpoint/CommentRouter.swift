//
//  CommentRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/posts/{post_id}/comments 경로 API 라우터
enum CommentRouter: RouterType {

    /// 댓글 또는 대댓글 작성
    case create(postId: String, body: CommentCreateRequestDTO)
    /// 댓글 또는 대댓글 수정
    case update(postId: String, commentId: String, body: CommentUpdateRequestDTO)
    /// 댓글 또는 대댓글 삭제
    case delete(postId: String, commentId: String)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .create(let postId, _):
            return "/v1/posts/\(postId)/comments"
        case .update(let postId, let commentId, _):
            return "/v1/posts/\(postId)/comments/\(commentId)"
        case .delete(let postId, let commentId):
            return "/v1/posts/\(postId)/comments/\(commentId)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .create:  return .post
        case .update:  return .put
        case .delete:  return .delete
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
        case .create(_, let body):     return body
        case .update(_, _, let body):  return body
        case .delete:                  return nil
        }
    }

    var queryItems: [URLQueryItem]? { nil }
}
