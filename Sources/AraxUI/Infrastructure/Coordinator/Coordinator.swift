//
//  Coordinator.swift
//  AraxUI
//
//  Created by Achmad Rijalu A on 17/12/26.
//

import UIKit

@MainActor
public protocol Coordinator: AnyObject {
    var navigationController: UINavigationController? { get }
}

@MainActor
public extension Coordinator {
    var navigationController: UINavigationController? {
        let top = UIApplication.shared.topViewController()
        return top as? UINavigationController ?? top?.navigationController
    }

    func push(_ viewController: UIViewController, animated: Bool = true) {
        navigationController?.pushViewController(viewController, animated: animated)
    }

    func pop(animated: Bool = true) {
        navigationController?.popViewController(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }

    func present(_ viewController: UIViewController, animated: Bool = true, completion: (() -> Void)? = nil) {
        UIApplication.shared.topViewController()?.present(viewController, animated: animated, completion: completion)
    }

    func dismiss(animated: Bool = true, completion: (() -> Void)? = nil) {
        UIApplication.shared.topViewController()?.dismiss(animated: animated, completion: completion)
    }
}
