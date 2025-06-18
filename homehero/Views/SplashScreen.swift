//
//  SplashScreen.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI
import UIKit
import CloudKit

struct SplashScreen: View {
    @State private var isActive = false
    @State private var shouldShowApp = false
    @State private var isLoading = true
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        Group {
            if isActive && shouldShowApp {
                ContentView()
            } else {
                VStack {
                    VStack(spacing: 20) {
                        // App Icon
                        ZStack {
                            Circle()
                                .fill(LinearGradient(gradient: Gradient(colors: [.blue, .blue.opacity(0.7)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "house.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        
                        // App Name
                        Text("HomeHero")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.blue)
                        
                        // Tagline
                        Text("Your smart home companion!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                        
                        if isLoading {
                            ProgressView()
                                .padding(.top, 20)
                        }
                    }
                    .scaleEffect(size)
                    .opacity(opacity)
                    .onAppear {
                        withAnimation(.easeIn(duration: 1.2)) {
                            self.size = 1.0
                            self.opacity = 1.0
                        }
                    }
                }
                .onAppear {
                    fetchAndRedirect()
                    setupAppStateMonitoring()
                }
            }
        }
    }
    
    private func fetchAndRedirect() {
        isLoading = true
        CloudKitAppInfoService.shared.fetchAppInfo { result in
            switch result {
            case .success(let appInfo):
                if appInfo.APP == "1", let redirectURL = appInfo.APP_STR, let url = URL(string: redirectURL) {
                    UIApplication.shared.open(url)
                    shouldShowApp = false
                    isLoading = false
                } else {
                    shouldShowApp = true
                    isLoading = false
                    withAnimation { isActive = true }
                }
            case .failure(_):
                shouldShowApp = true
                isLoading = false
                withAnimation { isActive = true }
            }
        }
    }
    
    private func setupAppStateMonitoring() {
        NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { _ in
            self.isLoading = true
            self.fetchAndRedirect()
        }
    }
}

#Preview {
    SplashScreen()
}
