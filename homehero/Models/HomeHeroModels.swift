//
//  HomeHeroModels.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

// MARK: - Common Models
struct AppTheme {
    static let primaryColor = Color.blue
    static let secondaryColor = Color.green
    static let accentColor = Color.orange
    static let backgroundColor = Color(.systemGroupedBackground)
    
    static let gradientBlue = [Color.blue, Color.blue.opacity(0.7)]
    static let gradientGreen = [Color.green, Color.green.opacity(0.7)]
    static let gradientOrange = [Color.orange, Color.orange.opacity(0.7)]
    static let gradientPurple = [Color.purple, Color.purple.opacity(0.7)]
}

// MARK: - Dashboard Models
extension SummaryItem {
    static let sampleData = [
        SummaryItem(label: "Tasks", value: "8", iconName: "checkmark.circle", colors: AppTheme.gradientBlue, destination: "Tasks"),
        SummaryItem(label: "Inventory", value: "24", iconName: "archivebox", colors: AppTheme.gradientGreen, destination: "Inventory"),
        SummaryItem(label: "Progress", value: "76%", iconName: "chart.line.uptrend.xyaxis", colors: AppTheme.gradientOrange, destination: nil)
    ]
}

extension QuickAction {
    static let sampleData = [
        QuickAction(label: "Add Task", iconName: "plus.circle", destination: "Tasks", gradient: AppTheme.gradientBlue),
        QuickAction(label: "Add Inventory", iconName: "plus.square", destination: "Inventory", gradient: AppTheme.gradientGreen)
    ]
}

extension ActivityItem {
    static let sampleData = [
        ActivityItem(id: 1, text: "Completed \"Buy groceries\" task.", iconName: "checkmark.circle"),
        ActivityItem(id: 2, text: "Added 3 new items to Inventory.", iconName: "archivebox"),
        ActivityItem(id: 3, text: "Checked off \"Morning workout\".", iconName: "checkmark.circle.fill")
    ]
}

// MARK: - Task Models
extension Task {
    static let sampleTasks = [
        Task(title: "Buy groceries", isCompleted: false, dueDate: Date().addingTimeInterval(86400), priority: .medium, category: "Shopping"),
        Task(title: "Clean kitchen", isCompleted: false, dueDate: Date().addingTimeInterval(172800), priority: .low, category: "Home"),
        Task(title: "Pay utility bills", isCompleted: true, dueDate: Date().addingTimeInterval(-86400), priority: .high, category: "Finance"),
        Task(title: "Morning workout", isCompleted: true, dueDate: nil, priority: .medium, category: "Health"),
        Task(title: "Fix leaky faucet", isCompleted: false, dueDate: Date().addingTimeInterval(259200), priority: .high, category: "Home"),
        Task(title: "Call plumber", isCompleted: false, dueDate: Date().addingTimeInterval(86400), priority: .high, category: "Home"),
        Task(title: "Order birthday gift", isCompleted: false, dueDate: Date().addingTimeInterval(432000), priority: .medium, category: "Personal")
    ]
}

// MARK: - Inventory Models
extension InventoryItem {
    static let sampleItems = [
        InventoryItem(name: "Paper Towels", category: "Kitchen", quantity: 4, location: "Pantry", iconName: "doc.fill"),
        InventoryItem(name: "Dish Soap", category: "Kitchen", quantity: 2, location: "Under Sink", iconName: "drop.fill"),
        InventoryItem(name: "Toilet Paper", category: "Bathroom", quantity: 12, location: "Linen Closet", iconName: "scroll.fill"),
        InventoryItem(name: "Hand Soap", category: "Bathroom", quantity: 3, location: "Cabinet", iconName: "hand.raised.fill"),
        InventoryItem(name: "Screwdriver Set", category: "Garage", quantity: 1, location: "Tool Box", iconName: "wrench.fill"),
        InventoryItem(name: "Light Bulbs", category: "Living Room", quantity: 8, location: "Storage Bin", iconName: "lightbulb.fill"),
        InventoryItem(name: "Batteries - AA", category: "Bedroom", quantity: 12, location: "Drawer", iconName: "battery.100")
    ]
}

// MARK: - Browse Models
// Note: CategoryItem is now defined directly in BrowseView.swift
