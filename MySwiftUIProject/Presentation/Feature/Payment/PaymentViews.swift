//
//  PaymentViews.swift
//  MySwiftUIProject
//

import SwiftUI

public struct PaymentScreen1: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Payment Step 1")
                .font(.largeTitle.bold())
            Button("Next: Step 2") {
                router.navigate(to: .payment(.screen2))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Payment 1")
    }
}

public struct PaymentScreen2: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Payment Step 2")
                .font(.largeTitle.bold())
                .foregroundColor(.blue)
            Button("Next: Step 3") {
                router.navigate(to: .payment(.screen3))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Payment 2")
    }
}

public struct PaymentScreen3: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Payment Step 3")
                .font(.largeTitle.bold())
            Button("Next: Step 4") {
                router.navigate(to: .payment(.screen4))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Payment 3")
    }
}

public struct PaymentScreen4: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Payment Step 4")
                .font(.largeTitle.bold())
            Button("Next: Step 5") {
                router.navigate(to: .payment(.screen5))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Payment 4")
    }
}

public struct PaymentScreen5: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Payment Step 5")
                .font(.largeTitle.bold())
                .foregroundColor(.red)
            
            Button("Pop directly to Step 2") {
                router.popToRoute(.payment(.screen2))
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            
            Button("Pop back (Normal)") {
                router.pop()
            }
            .buttonStyle(.bordered)
        }
        .navigationTitle("Payment 5")
    }
}
