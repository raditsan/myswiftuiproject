//
//  SupportViews.swift
//  MySwiftUIProject
//

import SwiftUI

public struct SupportScreen1: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Support Step 1")
                .font(.largeTitle.bold())
            Button("Next: Step 2") {
                router.navigate(to: .support(.screen2))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Support 1")
    }
}

public struct SupportScreen2: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Support Step 2")
                .font(.largeTitle.bold())
                .foregroundColor(.indigo)
            Button("Next: Step 3") {
                router.navigate(to: .support(.screen3))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Support 2")
    }
}

public struct SupportScreen3: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Support Step 3")
                .font(.largeTitle.bold())
            Button("Next: Step 4") {
                router.navigate(to: .support(.screen4))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Support 3")
    }
}

public struct SupportScreen4: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Support Step 4")
                .font(.largeTitle.bold())
            Button("Next: Step 5") {
                router.navigate(to: .support(.screen5))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Support 4")
    }
}

public struct SupportScreen5: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Support Step 5")
                .font(.largeTitle.bold())
                .foregroundColor(.red)
            
            Button("Pop directly to Step 2") {
                router.popToRoute(.support(.screen2))
            }
            .buttonStyle(.borderedProminent)
            .tint(.indigo)
            
            Button("Pop back (Normal)") {
                router.pop()
            }
            .buttonStyle(.bordered)
        }
        .navigationTitle("Support 5")
    }
}
