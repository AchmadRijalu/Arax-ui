//
//  AraxCoordinatorTests.swift
//  AraxUITests
//

import XCTest
import AraxUI // not @testable: proves a feature module gets everything from the public API

@MainActor
private protocol SampleCoordinating: Coordinator {
    var id: Int { get }
}

private final class SampleCoordinator: SampleCoordinating {
    let id: Int
    init(id: Int) { self.id = id }
}

/// Built before registration: proves `@AraxCoordinator` resolves lazily.
private final class Consumer {
    @AraxCoordinator var sample: SampleCoordinating
}

/// Writes no navigation code: push/pop/popToRoot come from `Coordinator`.
private final class PinnedCoordinator: Coordinator {
    let navigationController: UINavigationController?
    init(_ nav: UINavigationController) { navigationController = nav }
}

@MainActor
final class AraxCoordinatorTests: XCTestCase {

    func testLazyResolveCachesAndReregisterReplaces() {
        let consumer = Consumer()
        var builds = 0
        CoordinatorRegistry.register(SampleCoordinating.self) { builds += 1; return SampleCoordinator(id: 1) }

        XCTAssertEqual(consumer.sample.id, 1)
        XCTAssertTrue(consumer.sample === Consumer().sample, "same instance across consumers")
        XCTAssertEqual(builds, 1)

        CoordinatorRegistry.register(SampleCoordinating.self) { SampleCoordinator(id: 2) }
        XCTAssertEqual(consumer.sample.id, 2)

        consumer.sample = SampleCoordinator(id: 99)
        XCTAssertEqual(consumer.sample.id, 99, "local override wins")
        XCTAssertEqual(Consumer().sample.id, 2, "override stays local")
    }

    func testResolveIfRegisteredNilWhenMissing() {
        XCTAssertNil(CoordinatorRegistry.resolveIfRegistered(UnregisteredCoordinator.self))
    }

    func testBuiltInNavigationHelpers() {
        let root = UIViewController()
        let nav = UINavigationController(rootViewController: root)
        let coordinator = PinnedCoordinator(nav)

        coordinator.push(UIViewController(), animated: false)
        coordinator.push(UIViewController(), animated: false)
        XCTAssertEqual(nav.viewControllers.count, 3)

        coordinator.pop(animated: false)
        XCTAssertEqual(nav.viewControllers.count, 2)

        coordinator.popToRoot(animated: false)
        XCTAssertEqual(nav.viewControllers, [root])
    }
}

private final class UnregisteredCoordinator: Coordinator {}
