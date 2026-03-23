//
//  ChatLocalStorage.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation
import RealmSwift

/// Realm 기반 채팅 메시지 로컬 저장소
final class ChatLocalStorage {

    static let shared = ChatLocalStorage()

    private var realm: Realm {
        try! Realm()
    }

    private init() {}

    // MARK: - 조회

    /// 특정 채팅방의 모든 메시지를 시간순(오래된 순)으로 조회
    func fetchMessages(roomId: String) -> [ChatMessage] {
        realm.objects(ChatMessageObject.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: true)
            .map { $0.toDomain() }
    }

    /// 특정 채팅방의 마지막 메시지 날짜 (서버 동기화 기준점)
    func lastMessageDate(roomId: String) -> String? {
        realm.objects(ChatMessageObject.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: false)
            .first?
            .createdAt
    }

    // MARK: - 저장

    /// 메시지 배열을 Realm에 저장 (중복 시 업데이트)
    func saveMessages(_ messages: [ChatMessage]) {
        let objects = messages.map { ChatMessageObject(from: $0) }
        try? realm.write {
            realm.add(objects, update: .modified)
        }
    }

    /// 단일 메시지 저장
    func saveMessage(_ message: ChatMessage) {
        let object = ChatMessageObject(from: message)
        try? realm.write {
            realm.add(object, update: .modified)
        }
    }

    // MARK: - 삭제

    /// 특정 채팅방의 모든 메시지 삭제
    func deleteMessages(roomId: String) {
        let objects = realm.objects(ChatMessageObject.self)
            .where { $0.roomId == roomId }
        try? realm.write {
            realm.delete(objects)
        }
    }
}
