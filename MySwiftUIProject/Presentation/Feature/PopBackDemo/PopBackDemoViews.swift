//
//  PopBackDemoViews.swift
//  MySwiftUIProject
//
//  Created by raditsan on 14/07/26.
//

import SwiftUI

// MARK: - Screen A
public struct ScreenA: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Screen A")
                .font(.largeTitle.bold())
                .foregroundColor(.indigo)
            
            Text("This is the starting screen of the pop back demo (A -> B -> C -> D).")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button(action: {
                router.navigate(to: .demo(.screenB))
            }) {
                Text("Go to Screen B")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.indigo)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
        }
        .navigationTitle("Screen A")
    }
}

// MARK: - Screen B
public struct ScreenB: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Screen B")
                .font(.largeTitle.bold())
                .foregroundColor(.blue)
            
            Text("This is Screen B. We want to pop directly back here from Screen D.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button(action: {
                router.navigate(to: .demo(.screenC))
            }) {
                Text("Go to Screen C")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            
            Button(action: {
                router.navigate(to: .demo(.screenA))
            }) {
                Text("Go to Screen A")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
        }
        .navigationTitle("Screen B")
    }
}

// MARK: - Screen C
public struct ScreenC: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Screen C")
                .font(.largeTitle.bold())
                .foregroundColor(.teal)
            
            Text("This is Screen C. One step away from D.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button(action: {
                router.navigate(to: .demo(.screenD))
            }) {
                Text("Go to Screen D")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.teal)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
        }
        .navigationTitle("Screen C")
    }
}

// MARK: - Screen D
public struct ScreenD: View {
    @EnvironmentObject var router: AppRouter
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("Screen D")
                .font(.largeTitle.bold())
                .foregroundColor(.orange)
            
            Text("This is Screen D. From here, you can choose to pop back normally (to C) or pop back straight to B!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Pop back to B
            Button(action: {
                router.popToRoute(.demo(.screenB))
            }) {
                Text("Pop directly back to Screen B")
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.orange)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            
            // Pop back normally (to C)
            Button(action: {
                router.pop()
            }) {
                Text("Pop back to Screen C (Normal)")
                    .font(.body.bold())
                    .foregroundColor(.orange)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.orange, lineWidth: 2)
                    )
            }
            .padding(.horizontal, 40)
        }
        .navigationTitle("Screen D")
    }
}
