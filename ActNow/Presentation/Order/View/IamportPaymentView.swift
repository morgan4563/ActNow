//
//  IamportPaymentView.swift
//  ActNow
//

import SwiftUI
import UIKit
import iamport_ios

// MARK: - UIViewController (iamport V1 결제 호출)
// fullScreenCover 없이 기존 NavigationStack의 UINavigationController를 직접 사용.
// 0×0 오버레이로 뷰 계층에 embed → navigationController 상속 → push 1회만 발생.

final class IamportPaymentVC: UIViewController {

    private let userCode:  String
    private let payment:   IamportPayment
    private let onResult:  (IamportResponse?) -> Void
    private var didStart   = false  // 첫 결제 호출 여부
    private var didFinish  = false  // 콜백 중복 방지

    init(
        userCode: String,
        payment:  IamportPayment,
        onResult: @escaping (IamportResponse?) -> Void
    ) {
        self.userCode = userCode
        self.payment  = payment
        self.onResult = onResult
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if didStart {
            // iamport WebView가 pop되어 이 VC가 다시 보임.
            // iamport 콜백이 아직 호출되지 않은 경우(네이티브 백버튼 등) → 취소 처리
            if !didFinish {
                didFinish = true
                onResult(nil)
            }
            return
        }

        guard let nav = navigationController else { return }
        didStart = true
        Iamport.shared.payment(
            navController: nav,
            userCode:      userCode,
            payment:       payment
        ) { [weak self] response in
            guard let self, !self.didFinish else { return }
            self.didFinish = true
            self.onResult(response)
        }
    }
}

// MARK: - SwiftUI Representable

struct IamportPaymentView: UIViewControllerRepresentable {

    let userCode: String
    let payment:  IamportPayment
    let onResult: (IamportResponse?) -> Void

    func makeUIViewController(context: Context) -> IamportPaymentVC {
        IamportPaymentVC(userCode: userCode, payment: payment, onResult: onResult)
    }

    func updateUIViewController(_ uiViewController: IamportPaymentVC, context: Context) {}
}
