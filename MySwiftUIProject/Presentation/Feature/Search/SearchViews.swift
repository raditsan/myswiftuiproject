//
//  SearchViews.swift
//  MySwiftUIProject
//

import SwiftUI

public struct SearchScreen1: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Search Step 1")
                .font(.largeTitle.bold())
            Button("Next: Step 2") {
                router.navigate(to: .search(.screen2))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Search 1")
    }
}

public struct SearchScreen2: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Search Step 2")
                .font(.largeTitle.bold())
                .foregroundColor(.orange)
            Button("Next: Step 3") {
                router.navigate(to: .search(.screen3))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Search 2")
    }
}

public struct SearchScreen3: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Search Step 3")
                .font(.largeTitle.bold())
            Button("Next: Step 4") {
                router.navigate(to: .search(.screen4))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Search 3")
    }
}

public struct SearchScreen4: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Search Step 4")
                .font(.largeTitle.bold())
            Button("Next: Step 5") {
                router.navigate(to: .search(.screen5))
            }
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Search 4")
    }
}

public struct SearchScreen5: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Search Step 5")
                .font(.largeTitle.bold())
                .foregroundColor(.red)
            
            Button("Pop directly to Step 2") {
                router.popToRoute(.search(.screen2))
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            
            Button("Pop back (Normal)") {
                router.pop()
            }
            .buttonStyle(.bordered)
        }
        .navigationTitle("Search 5")
    }
}
