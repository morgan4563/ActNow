//
//  FilterModels.swift
//  ActNow
//

import Foundation

// MARK: - Country

enum Country: String, CaseIterable, Identifiable {
    case korea       = "대한민국"
    case japan       = "일본"
    case philippines = "필리핀"
    case thailand    = "태국"
    case australia   = "호주"

    var id: String { rawValue }

    var flagImage: ActNowImage {
        switch self {
        case .korea:       return .korea
        case .japan:       return .japan
        case .philippines: return .philippines
        case .thailand:    return .thailand
        case .australia:   return .australia
        }
    }

    /// 국가 대표 좌표 (위도, 경도)
    var coordinate: (latitude: Double, longitude: Double) {
        switch self {
        case .korea:       return (37.5665,  126.9780)  // 서울
        case .japan:       return (35.6762,  139.6503)  // 도쿄
        case .philippines: return (14.5995,  120.9842)  // 마닐라
        case .thailand:    return (13.7563,  100.5018)  // 방콕
        case .australia:   return (-33.8688, 151.2093)  // 시드니
        }
    }
}

// MARK: - ActivityCategory

enum ActivityCategory: String, CaseIterable, Identifiable {
    case sightseeing = "관광"
    case tour        = "투어"
    case packageTour = "패키지"
    case exciting    = "익사이팅"
    case experience  = "체험"
    case random      = "랜덤"

    var id: String { rawValue }

    /// 네비게이션 타이틀용 영문 대문자 표기
    var displayTitle: String {
        switch self {
        case .sightseeing: return "SIGHTSEEING"
        case .tour:        return "TOUR"
        case .packageTour: return "PACKAGE"
        case .exciting:    return "EXCITING"
        case .experience:  return "EXPERIENCE"
        case .random:      return "RANDOM"
        }
    }
}

// MARK: - PostSortType

enum PostSortType {
    case createdAt
    case likes

    var orderBy: String {
        switch self {
        case .createdAt: return "latest"
        case .likes:     return "likes"
        }
    }

    var buttonTitle: String {
        switch self {
        case .createdAt: return "최신순"
        case .likes:     return "인기순"
        }
    }

    mutating func toggle() {
        self = (self == .createdAt) ? .likes : .createdAt
    }
}
