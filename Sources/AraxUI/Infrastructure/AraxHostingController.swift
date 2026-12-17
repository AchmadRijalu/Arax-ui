//
//  AraxHostingController.swift
//  AraxUI
//
//  Created by Achmad Rijalu A on 17/12/26.
//

import UIKit
import SwiftUI

open class AraxHostingController<Content: View>: UIHostingController<Content>, UIGestureRecognizerDelegate {

    open var canSwipeBack = true

    private let hidesNavigationBar: Bool

    public init(hidesNavigationBar: Bool = true, @ViewBuilder content: @MainActor () -> Content) {
        self.hidesNavigationBar = hidesNavigationBar
        super.init(rootView: content())
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(hidesNavigationBar, animated: animated)
    }

    open override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        navigationController?.interactivePopGestureRecognizer?.isEnabled = canSwipeBack
    }

    deinit { print("deinit Screen \(self)") }

    @MainActor @preconcurrency required dynamic public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
