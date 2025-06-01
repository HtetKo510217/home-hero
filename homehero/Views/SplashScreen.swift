//
//  SplashScreen.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI
import UIKit

struct SplashScreen: View {
    @State private var isActive = false
    @State private var shouldShowApp = false
    @State private var isLoading = true
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        Group {
            if isActive && shouldShowApp {
                MainTabView()
            } else {
                VStack {
                    VStack(spacing: 20) {
                        // App Icon
                        ZStack {
                            Circle()
                                .fill(LinearGradient(gradient: Gradient(colors: [Color("PrimaryColor"), Color("PrimaryColor").opacity(0.7)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "house.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        
                        // App Name
                        Text("HomeHero")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color("PrimaryColor"))
                        
                        // Tagline
                        Text("Your home, your tasks, your tools—all in one place.")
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
                    
                    // Setup app state monitoring
                    setupAppStateMonitoring()
                }
            }
        }
    }
    
    private func fetchAndRedirect() {
        // Use the Task type from Swift concurrency
        // Fully qualify it to avoid conflict with our Task model
        _Concurrency.Task {
            do {
                let appInfoList = try await NetworkService.shared.fetchAppInfo()
                if let appInfo = appInfoList.first(where: { $0.APP == "1" }), let redirectURL = appInfo.APP_STR, let url = URL(string: redirectURL) {
                    // Open the URL
                    await MainActor.run {
                        UIApplication.shared.open(url)
                        shouldShowApp = false
                        isLoading = false
                    }
                } else {
                    // Show the app
                    await MainActor.run {
                        shouldShowApp = true
                        isLoading = false
                        withAnimation {
                            isActive = true
                        }
                    }
                }
            } catch {
                // In case of error, show the app
                await MainActor.run {
                    shouldShowApp = true
                    isLoading = false
                    withAnimation {
                        isActive = true
                    }
                }
            }
        }
    }
    
    private func setupAppStateMonitoring() {
        // Monitor app state changes (similar to AppState in React Native)
        NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { _ in
            // App is becoming active again, re-check redirection
            self.isLoading = true
            self.fetchAndRedirect()
        }
    }
}

#Preview {
    SplashScreen()
}
