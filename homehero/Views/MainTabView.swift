//
//  MainTabView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI
import UIKit

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)
            
            InventoryView()
                .tabItem {
                    Label("Inventory", systemImage: "archivebox")
                }
                .tag(1)
            
            TasksView()
                .tabItem {
                    Label("Tasks", systemImage: "checkmark.circle")
                }
                .tag(2)
            
            BrowseView()
                .tabItem {
                    Label("Browse", systemImage: "book")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(4)
        }
        .onChange(of: selectedTab) { oldValue, newValue in
            // This triggers a UI update when the tab changes
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
        }
        .accentColor(Color("AccentColor"))
    }
}

#Preview {
    MainTabView()
}
