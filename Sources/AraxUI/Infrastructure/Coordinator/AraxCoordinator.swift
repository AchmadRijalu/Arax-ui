//
//  AraxCoordinator.swift
//  AraxUI
//
//  Created by Achmad Rijalu A on 17/12/26.
//

import UIKit

@MainActor
public enum CoordinatorRegistry {
    private static var factories: [ObjectIdentifier: () -> Any] = [:]
    private static var instances: [ObjectIdentifier: Any] = [:]

    public static func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        let key = ObjectIdentifier(type)
        factories[key] = factory
        instances[key] = nil
    }

    public static func resolve<T>(_ type: T.Type = T.self) -> T {
        guard let value = resolveIfRegistered(type) else {
            fatalError("No coordinator registered for \(type). Call CoordinatorRegistry.register(\(type).self) at app launch.")
        }
        return value
    }

    public static func resolveIfRegistered<T>(_ type: T.Type = T.self) -> T? {
        let key = ObjectIdentifier(type)
        if let cached = instances[key] as? T { return cached }
        guard let value = factories[key]?() as? T else { return nil }
        instances[key] = value
        return value
    }
}

@propertyWrapper
public struct AraxCoordinator<T> {
    private var override: T?

    public nonisolated init() {}

    @MainActor
    public var wrappedValue: T {
        get { override ?? CoordinatorRegistry.resolve(T.self) }
        set { override = newValue }
    }
}
