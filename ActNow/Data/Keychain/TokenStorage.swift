//
//  TokenStorage.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Security

/// Keychain 기반 토큰 저장소
/// - Access Token, Refresh Token을 Keychain에 저장/조회/삭제
/// - UserDefaults 사용 금지 (보안 이슈)
final class TokenStorage {

    static let shared = TokenStorage()

    private enum Key: String {
        case accessToken
        case refreshToken
        case userId
        case nick
    }

    private init() {}

    // MARK: - 토큰 접근

    var accessToken: String? {
        get { read(key: .accessToken) }
        set {
            if let newValue {
                save(key: .accessToken, value: newValue)
            } else {
                delete(key: .accessToken)
            }
        }
    }

    var refreshToken: String? {
        get { read(key: .refreshToken) }
        set {
            if let newValue {
                save(key: .refreshToken, value: newValue)
            } else {
                delete(key: .refreshToken)
            }
        }
    }

    var userId: String? {
        get { read(key: .userId) }
        set {
            if let newValue {
                save(key: .userId, value: newValue)
            } else {
                delete(key: .userId)
            }
        }
    }

    var nick: String? {
        get { read(key: .nick) }
        set {
            if let newValue {
                save(key: .nick, value: newValue)
            } else {
                delete(key: .nick)
            }
        }
    }

    /// 로그아웃 시 모든 토큰 및 유저 정보 삭제
    func clearAll() {
        delete(key: .accessToken)
        delete(key: .refreshToken)
        delete(key: .userId)
        delete(key: .nick)
    }

    // MARK: - Keychain CRUD

    /// 저장 (기존 값이 있으면 업데이트, 없으면 새로 추가)
    private func save(key: Key, value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        if status == errSecItemNotFound {
            var newQuery = query
            newQuery[kSecValueData as String] = data
            SecItemAdd(newQuery as CFDictionary, nil)
        }
    }

    private func read(key: Key) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private func delete(key: Key) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]
        SecItemDelete(query as CFDictionary)
    }
}
