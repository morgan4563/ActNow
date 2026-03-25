//
//  EventWebView.swift
//  ActNow
//

import SwiftUI
import WebKit

struct EventWebView: View {

    let urlPath: String

    @State private var isLoading = true
    @State private var attendanceMessage: String?
    @State private var showAlert = false

    var body: some View {
        ZStack {
            WebViewRepresentable(
                urlPath: urlPath,
                isLoading: $isLoading,
                onAttendanceComplete: { count in
                    attendanceMessage = "\(count)번째 출석 완료!"
                    showAlert = true
                }
            )

            if isLoading {
                ProgressView()
                    .tint(Color.deepSeafoam)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("이벤트")
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.gray90)
            }
        }
        .alert("출석체크", isPresented: $showAlert) {
            Button("확인") {}
        } message: {
            Text(attendanceMessage ?? "출석이 완료되었습니다!")
        }
    }
}

// MARK: - WKWebView Representable

private struct WebViewRepresentable: UIViewRepresentable {

    let urlPath: String
    @Binding var isLoading: Bool
    let onAttendanceComplete: (Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        // 메시지 핸들러 등록
        let controller = WKUserContentController()
        controller.add(context.coordinator, name: "click_attendance_button")
        controller.add(context.coordinator, name: "complete_attendance")

        let config = WKWebViewConfiguration()
        config.userContentController = controller

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        context.coordinator.webView = webView

        // URL 로드 (SeSACKey 헤더 포함)
        let urlString = BaseURL.activityURL + urlPath
        if let url = URL(string: urlString) {
            var request = URLRequest(url: url)
            request.setValue(SecretKey.SecretAPIKey, forHTTPHeaderField: "SeSACKey")
            webView.load(request)
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    // MARK: - Coordinator

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {

        let parent: WebViewRepresentable
        weak var webView: WKWebView?

        init(parent: WebViewRepresentable) {
            self.parent = parent
        }

        // MARK: - WKScriptMessageHandler (웹 → 앱)

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            switch message.name {
            case "click_attendance_button":
                // 출석 버튼 클릭 → 앱이 웹에 accessToken 전달
                guard let accessToken = TokenStorage.shared.accessToken else { return }
                webView?.evaluateJavaScript("requestAttendance('\(accessToken)')")

            case "complete_attendance":
                // 출석 완료 → 출석 횟수 추출
                let count = message.body as? Int ?? 0
                DispatchQueue.main.async {
                    self.parent.onAttendanceComplete(count)
                }

            default:
                break
            }
        }

        // MARK: - WKNavigationDelegate (로딩 상태)

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.isLoading = false
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async {
                self.parent.isLoading = false
            }
        }
    }
}
