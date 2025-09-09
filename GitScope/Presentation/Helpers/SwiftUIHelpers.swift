//
//  SwiftUIHelpers.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import SwiftUI
import CasePaths

struct AddButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .padding(12)
        }
        .accessibilityLabel("Added")
    }
}

extension View {
    func sheet<Value, Content>(
        unwrap optionalValue: Binding<Value?>,
        @ViewBuilder content: @escaping (Binding<Value>) -> Content
    ) -> some View where Value: Identifiable, Content: View {
        sheet(item: optionalValue) { _ in
            if let value = Binding(unwrap: optionalValue) {
                content(value)
            }
        }
    }
    
    func sheet<Enum, Case, Content>(
        unwrap item: Binding<Enum?>,
        `case` casePath: AnyCasePath<Enum, Case>,
        @ViewBuilder content: @escaping (Binding<Case>) -> Content
    ) -> some View where Case: Identifiable, Content: View {
        sheet(item: item.case(casePath)) { _ in
            if let value = Binding(unwrap: item.case(casePath)) {
                content(value)
            }
        }
    }
}

extension Binding {
    init?(unwrap binding: Binding<Value?>) {
        guard let wrappedValue = binding.wrappedValue
        else { return nil }
        
        self.init(
            get: { wrappedValue },
            set: { binding.wrappedValue = $0 }
        )
    }
}

extension Binding {
    func isPresent<Wrapped>() -> Binding<Bool> where Value == Wrapped? {
        .init(
            get: {
                self.wrappedValue != nil
            },
            set: { isPresented in
                if !isPresented {
                    self.wrappedValue = nil
                }
            }
        )
    }
}

extension Binding {
    func didSet(_ callback: @escaping (Value) -> Void) -> Self {
        .init(
            get: { self.wrappedValue },
            set: {
                self.wrappedValue = $0
                callback($0)
            }
        )
    }
}

extension Binding {
    func `case`<Enum, Case>(_ casePath: AnyCasePath<Enum, Case>) -> Binding<Case?> where Value == Enum? {
        Binding<Case?>(
            get: {
                guard
                    let wrappedValue = self.wrappedValue,
                    let `case` = casePath.extract(from: wrappedValue)
                else { return nil }
                return `case`
            },
            set: { `case` in
                if let `case` = `case` {
                    self.wrappedValue = casePath.embed(`case`)
                } else {
                    self.wrappedValue = nil
                }
            }
        )
    }
}

extension NavigationLink {
    init<Value, WrappedDestination>(
        unwrap optionalValue: Binding<Value?>,
        onNavigate: @escaping (Bool) -> Void,
        @ViewBuilder destination: @escaping (Binding<Value>) -> WrappedDestination,
        @ViewBuilder label: @escaping () -> Label
    )
    where Destination == WrappedDestination?
    {
        self.init(
            isActive: optionalValue.isPresent().didSet(onNavigate),
            destination: {
                if let value = Binding(unwrap: optionalValue) {
                    destination(value)
                }
            },
            label: label
        )
    }
    
    init<Enum, Case, WrappedDestination>(
        unwrap optionalValue: Binding<Enum?>,
        case casePath: AnyCasePath<Enum, Case>,
        onNavigate: @escaping (Bool) -> Void,
        @ViewBuilder destination: @escaping (Binding<Case>) -> WrappedDestination,
        @ViewBuilder label: @escaping () -> Label
    )
    where Destination == WrappedDestination?
    {
        self.init(
            unwrap: optionalValue.case(casePath),
            onNavigate: onNavigate,
            destination: destination,
            label: label
        )
    }
}
