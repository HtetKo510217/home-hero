//
//  DashboardView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

struct SummaryItem: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let iconName: String
    let colors: [Color]
    let destination: String?
}

struct QuickAction: Identifiable {
    let id = UUID()
    let label: String
    let iconName: String
    let destination: String
    let gradient: [Color]
}

struct ActivityItem: Identifiable {
    let id: Int
    let text: String
    let iconName: String
}

struct DashboardView: View {
    @State private var fabOpen = false
    
    let summaryData: [SummaryItem] = [
        SummaryItem(label: "Tasks", value: "8", iconName: "checkmark.circle", colors: [Color.blue, Color.blue.opacity(0.7)], destination: "Tasks"),
        SummaryItem(label: "Inventory", value: "24", iconName: "archivebox", colors: [Color.green, Color.green.opacity(0.7)], destination: "Inventory"),
        SummaryItem(label: "Progress", value: "76%", iconName: "chart.line.uptrend.xyaxis", colors: [Color.orange, Color.orange.opacity(0.7)], destination: nil)
    ]
    
    let quickActions: [QuickAction] = [
        QuickAction(label: "Add Task", iconName: "plus.circle", destination: "Tasks", gradient: [Color.blue, Color.blue.opacity(0.7)]),
        QuickAction(label: "Add Inventory", iconName: "plus.square", destination: "Inventory", gradient: [Color.green, Color.green.opacity(0.7)])
    ]
    
    let recentActivity: [ActivityItem] = [
        ActivityItem(id: 1, text: "Completed \"Buy groceries\" task.", iconName: "checkmark.circle"),
        ActivityItem(id: 2, text: "Added 3 new items to Inventory.", iconName: "archivebox"),
        ActivityItem(id: 3, text: "Checked off \"Morning workout\".", iconName: "checkmark.circle.fill")
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerView
                    
                    // Summary Cards
                    summaryCardsView
                    
                    // Quick Actions
                    quickActionsView
                    
                    // Recent Activity
                    activityCardView
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarHidden(true)
            .overlay(
                fabButton
                    .padding(.trailing, 20)
                    .padding(.bottom, 20),
                alignment: .bottomTrailing
            )
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                // Home icon with gradient background
                Image(systemName: "house.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(
                        LinearGradient(gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]), 
                                       startPoint: .topLeading, 
                                       endPoint: .bottomTrailing)
                    )
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("👋 Welcome!")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    Text("Your home, your tasks, your tools—all in one place.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true) // Ensures text wraps properly
                }
                .padding(.trailing, 8)
                
                Spacer()
                
                // Settings button with gradient
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gear")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color.orange, Color.orange.opacity(0.7)]), 
                                           startPoint: .topLeading, 
                                           endPoint: .bottomTrailing)
                        )
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 3)
            )
        }
        .padding(.top, 10)
    }
    
    // MARK: - Summary Cards View
    private var summaryCardsView: some View {
        HStack(spacing: 8) {
            ForEach(summaryData) { item in
                if let destination = item.destination {
                    NavigationLink(destination: destinationView(for: destination)) {
                        summaryCard(item: item)
                    }
                    .buttonStyle(PlainButtonStyle())
                } else {
                    summaryCard(item: item)
                }
            }
        }
    }
    
    private func summaryCard(item: SummaryItem) -> some View {
        VStack(alignment: .center, spacing: 4) {
            // Icon
            Image(systemName: item.iconName)
                .font(.system(size: 18))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(item.colors[0])
                .clipShape(Circle())
                .padding(.bottom, 4)
            
            // Value
            Text(item.value)
                .font(.title3)
                .fontWeight(.bold)
            
            // Label
            Text(item.label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(item.colors[0].opacity(0.15))
        )
    }
    
    // MARK: - Quick Actions View
    private var quickActionsView: some View {
        HStack(spacing: 8) {
            ForEach(quickActions) { action in
                NavigationLink(destination: destinationView(for: action.destination)) {
                    HStack(spacing: 8) {
                        // Icon
                        Image(systemName: action.iconName)
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                            .background(action.gradient[0])
                            .clipShape(Circle())
                        
                        Text(action.label)
                            .font(.system(size: 15))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // MARK: - Activity Card View
    private var activityCardView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Recent Activity")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 4)
            
            ForEach(recentActivity) { item in
                HStack(alignment: .center, spacing: 10) {
                    // Activity icon - simplified to match the image
                    Image(systemName: item.iconName)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.blue)
                        .clipShape(Circle())
                    
                    Text(item.text)
                        .font(.system(size: 16))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                
                if item.id != recentActivity.last?.id {
                    Divider()
                        .padding(.leading, 50)
                        .padding(.trailing, 16)
                        .padding(.vertical, 0)
                }
            }
            .padding(.bottom, 6)
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 2)
        )
    }
    
    // MARK: - FAB Button
    private var fabButton: some View {
        VStack(spacing: 15) {
            if fabOpen {
                ForEach(quickActions.reversed()) { action in
                    NavigationLink(destination: destinationView(for: action.destination)) {
                        HStack {
                            Text(action.label)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                                )
                            
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(gradient: Gradient(colors: action.gradient), startPoint: .leading, endPoint: .trailing))
                                    .frame(width: 40, height: 40)
                                
                                Image(systemName: action.iconName)
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            Button(action: {
                withAnimation(.spring()) {
                    fabOpen.toggle()
                }
            }) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]), startPoint: .leading, endPoint: .trailing))
                        .frame(width: 60, height: 60)
                        .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: fabOpen ? "xmark" : "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    private func destinationView(for destination: String) -> some View {
        switch destination {
        case "Tasks":
            return AnyView(TasksView())
        case "Inventory":
            return AnyView(InventoryView())
        case "Browse":
            return AnyView(BrowseView())
        case "Settings":
            return AnyView(SettingsView())
        default:
            return AnyView(EmptyView())
        }
    }
}

#Preview {
    DashboardView()
}
