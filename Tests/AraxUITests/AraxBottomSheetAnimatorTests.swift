//
//  AraxBottomSheetAnimatorTests.swift
//  AraxUITests
//

import XCTest
@testable import AraxUI

@MainActor
final class AraxBottomSheetAnimatorTests: XCTestCase {

    /// A `.custom` presentation leaves the presenting view in place, so UIKit
    /// hands the animator nil for `view(forKey: .from)` while presenting and
    /// nil for `view(forKey: .to)` while dismissing. The animator used to
    /// require both, returned early, and never called `completeTransition`,
    /// which left the screen dimmed with no sheet and blocked further taps.
    func testPresentCompletesWhenPresenterViewIsNil() {
        let presenter = UIViewController()
        let sheet = AraxBottomSheet(image: nil, title: "Title", message: nil)
        let context = FakeTransitionContext(from: presenter, to: sheet, fromView: nil, toView: sheet.view)
        context.completed = expectation(description: "completeTransition")

        AraxBottomSheetAnimator(isPresenting: true).animateTransition(using: context)

        wait(for: [context.completed!], timeout: 2)
        XCTAssertEqual(context.didComplete, true)
        XCTAssertIdentical(sheet.view.superview, context.containerView)
        XCTAssertEqual(sheet.view.frame, context.finalFrame(for: sheet))
    }

    func testDismissCompletesWhenPresenterViewIsNil() {
        let presenter = UIViewController()
        let sheet = AraxBottomSheet(image: nil, title: "Title", message: nil)
        let context = FakeTransitionContext(from: sheet, to: presenter, fromView: sheet.view, toView: nil)
        context.containerView.addSubview(sheet.view)
        context.completed = expectation(description: "completeTransition")

        AraxBottomSheetAnimator(isPresenting: false).animateTransition(using: context)

        wait(for: [context.completed!], timeout: 2)
        XCTAssertEqual(context.didComplete, true)
        XCTAssertNil(sheet.view.superview)
    }
}

private final class FakeTransitionContext: NSObject, UIViewControllerContextTransitioning {
    let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    let isAnimated = true
    let isInteractive = false
    let transitionWasCancelled = false
    let presentationStyle: UIModalPresentationStyle = .custom
    let targetTransform: CGAffineTransform = .identity

    var completed: XCTestExpectation?
    private(set) var didComplete: Bool?

    private let controllers: [UITransitionContextViewControllerKey: UIViewController]
    private let views: [UITransitionContextViewKey: UIView]

    init(from: UIViewController, to: UIViewController, fromView: UIView?, toView: UIView?) {
        controllers = [.from: from, .to: to]
        var views: [UITransitionContextViewKey: UIView] = [:]
        views[.from] = fromView
        views[.to] = toView
        self.views = views
    }

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? { controllers[key] }
    func view(forKey key: UITransitionContextViewKey) -> UIView? { views[key] }
    func initialFrame(for vc: UIViewController) -> CGRect { .zero }
    func finalFrame(for vc: UIViewController) -> CGRect { CGRect(x: 0, y: 544, width: 390, height: 300) }

    func completeTransition(_ didComplete: Bool) {
        self.didComplete = didComplete
        completed?.fulfill()
    }

    func updateInteractiveTransition(_ percentComplete: CGFloat) {}
    func finishInteractiveTransition() {}
    func cancelInteractiveTransition() {}
    func pauseInteractiveTransition() {}
}
