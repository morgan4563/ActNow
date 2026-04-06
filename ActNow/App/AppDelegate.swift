//
//  AppDelegate.swift
//  ActNow
//

import UIKit
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import RxSwift

final class AppDelegate: NSObject, UIApplicationDelegate {

    private let disposeBag = DisposeBag()

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()

        Messaging.messaging().delegate = self

        // 앱 실행 시 FCM 토큰 직접 요청
        // → delegate는 토큰이 "변경됐을 때"만 호출되므로,
        //   자동로그인 재실행 시에도 서버에 토큰이 확실히 등록되도록 여기서 처리
        Messaging.messaging().token { [weak self] token, error in
            if let error {
                print("❌ FCM Token 오류: \(error)")
                return
            }
            guard let token, let self else { return }
            print("✅ FCM Token: \(token)")
            UserDefaults.standard.set(token, forKey: "fcmToken")

            // 자동로그인 상태라면 서버에 즉시 토큰 등록
            guard TokenStorage.shared.accessToken != nil else { return }
            self.updateDeviceTokenToServer(token)
        }

        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .badge, .sound]
        ) { granted, _ in
            guard granted else { return }
            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }

        return true
    }

    // MARK: - FCM 토큰 서버 등록 (공통)

    func updateDeviceTokenToServer(_ token: String) {
        DefaultUserRepository()
            .updateDeviceToken(token)
            .subscribe(on: ConcurrentDispatchQueueScheduler(qos: .background))
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { _ in print("✅ 서버 FCM 토큰 등록 완료") },
                onFailure: { error in print("❌ 서버 FCM 토큰 등록 실패: \(error)") }
            )
            .disposed(by: disposeBag)
    }

    // APNs Device Token → Firebase에 전달 (FCM이 APNs와 통신할 때 사용)
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Messaging.messaging().apnsToken = deviceToken
    }
}

// MARK: - MessagingDelegate

extension AppDelegate: MessagingDelegate {

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken else { return }

        print("✅ FCM Token (delegate): \(fcmToken)")

        // FCM 토큰 로컬 저장
        UserDefaults.standard.set(fcmToken, forKey: "fcmToken")

        // 이미 로그인된 상태라면 서버 토큰 갱신
        guard TokenStorage.shared.accessToken != nil else { return }
        updateDeviceTokenToServer(fcmToken)
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension AppDelegate: UNUserNotificationCenterDelegate {

    // 포그라운드 상태에서도 알림 표시
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .badge, .sound])
    }

    // 알림 탭했을 때
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo

        // 채팅방 딥링크 처리
        if let chatRoomId = userInfo["chatRoomId"] as? String {
            NotificationCenter.default.post(
                name: .chatRoomDeeplink,
                object: nil,
                userInfo: ["chatRoomId": chatRoomId]
            )
        }

        completionHandler()
    }
}
