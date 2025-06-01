//
//  InventoryView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

struct InventoryItem: Identifiable {
    let id: UUID
    let name: String
    let category: String
    let quantity: Int
    let location: String
    let iconName: String
    
    init(id: UUID = UUID(), name: String, category: String, quantity: Int, location: String, iconName: String) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = quantity
        self.location = location
        self.iconName = iconName
    }
}

struct InventoryView: View {
    @State private var searchText = ""
    @State private var selectedCategory: String? = nil
    @State private var showingAddSheet = false
    @State private var showingDeleteAlert = false
    @State private var itemToDelete: InventoryItem? = nil
    @State private var itemToEdit: InventoryItem? = nil
    @State private var showingEditSheet = false
    @State private var inventoryItems: [InventoryItem] = [
        InventoryItem(name: "Paper Towels", category: "Kitchen", quantity: 4, location: "Pantry", iconName: "doc.fill"),
        InventoryItem(name: "Dish Soap", category: "Kitchen", quantity: 2, location: "Under Sink", iconName: "drop.fill"),
        InventoryItem(name: "Toilet Paper", category: "Bathroom", quantity: 12, location: "Linen Closet", iconName: "scroll.fill"),
        InventoryItem(name: "Hand Soap", category: "Bathroom", quantity: 3, location: "Cabinet", iconName: "hand.raised.fill"),
        InventoryItem(name: "Screwdriver Set", category: "Garage", quantity: 1, location: "Tool Box", iconName: "wrench.fill"),
        InventoryItem(name: "Light Bulbs", category: "Living Room", quantity: 8, location: "Storage Bin", iconName: "lightbulb.fill"),
        InventoryItem(name: "Batteries - AA", category: "Bedroom", quantity: 12, location: "Drawer", iconName: "battery.100")
    ]
    
    let categories = ["All", "Kitchen", "Bathroom", "Garage", "Living Room", "Bedroom"]
    
    var filteredItems: [InventoryItem] {
        var filtered = inventoryItems
        
        if let category = selectedCategory, category != "All" {
            filtered = filtered.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { 
                $0.name.lowercased().contains(searchText.lowercased()) ||
                $0.category.lowercased().contains(searchText.lowercased()) ||
                $0.location.lowercased().contains(searchText.lowercased())
            }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                searchBar
                
                // Category Filter
                categoryFilter
                
                // Inventory List
                List {
                    ForEach(filteredItems) { item in
                        inventoryRow(item: item)
                            .contextMenu {
                                Button(action: {
                                    itemToEdit = item
                                    showingEditSheet = true
                                }) {
                                    Label("Edit", systemImage: "pencil")
                                }
                                
                                Button(action: {
                                    itemToDelete = item
                                    showingDeleteAlert = true
                                }) {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    itemToDelete = item
                                    showingDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    itemToEdit = item
                                    showingEditSheet = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                    }
                    .onDelete(perform: deleteItems)
                }
                .listStyle(InsetGroupedListStyle())
            }
            .navigationTitle("Inventory")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddSheet = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        // For testing edit functionality
                        if let firstItem = inventoryItems.first {
                            itemToEdit = firstItem
                            showingEditSheet = true
                        }
                    }) {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddInventoryView(isPresented: $showingAddSheet, onSave: { newItem in
                    inventoryItems.append(newItem)
                    HapticManager.shared.impact(style: .medium)
                })
            }
            .sheet(isPresented: $showingEditSheet) {
                if let item = itemToEdit {
                    EditInventoryView(isPresented: $showingEditSheet, item: item, onSave: { updatedItem in
                        // Since InventoryItem properties are immutable (let constants),
                        // we need to create a new item with the same ID and updated properties
                        if let index = inventoryItems.firstIndex(where: { $0.id == item.id }) {
                            // Remove the old item and insert the new one at the same index
                            inventoryItems.remove(at: index)
                            inventoryItems.insert(updatedItem, at: index)
                            HapticManager.shared.impact(style: .medium)
                        }
                    })
                }
            }
            .alert("Delete Item", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let item = itemToDelete,
                       let index = inventoryItems.firstIndex(where: { $0.id == item.id }) {
                        inventoryItems.remove(at: index)
                        HapticManager.shared.notification(type: .success)
                    }
                }
            } message: {
                if let item = itemToDelete {
                    Text("Are you sure you want to delete '\(item.name)'?")
                } else {
                    Text("Are you sure you want to delete this item?")
                }
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search inventory...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    Button(action: {
                        selectedCategory = category == "All" ? nil : category
                    }) {
                        Text(category)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedCategory == category || (category == "All" && selectedCategory == nil) ? 
                                          Color.blue : Color(.systemGray6))
                            )
                            .foregroundColor(selectedCategory == category || (category == "All" && selectedCategory == nil) ? 
                                            .white : .primary)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }
    
    // MARK: - Inventory Row
    private func inventoryRow(item: InventoryItem) -> some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(categoryColor(for: item.category))
                    .frame(width: 40, height: 40)
                
                Image(systemName: item.iconName)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                
                HStack {
                    Text(item.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text(item.location)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text("\(item.quantity)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .frame(width: 40)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Helper Functions
    private func categoryColor(for category: String) -> Color {
        switch category {
        case "Kitchen":
            return .blue
        case "Bathroom":
            return .purple
        case "Garage":
            return .orange
        case "Living Room":
            return .green
        case "Bedroom":
            return .pink
        default:
            return .gray
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { filteredItems[$0] }
        inventoryItems.removeAll(where: { item in
            itemsToDelete.contains(where: { $0.id == item.id })
        })
        HapticManager.shared.notification(type: .success)
    }
}

// MARK: - Add Inventory View
struct AddInventoryView: View {
    @Binding var isPresented: Bool
    var onSave: (InventoryItem) -> Void
    
    @State private var itemName = ""
    @State private var itemCategory = "Kitchen"
    @State private var itemQuantity = 1
    @State private var itemLocation = ""
    @State private var itemIcon = "box.fill"
    
    let categories = ["Kitchen", "Bathroom", "Garage", "Living Room", "Bedroom", "Other"]
    let icons = ["box.fill", "doc.fill", "drop.fill", "scroll.fill", "hand.raised.fill", "wrench.fill", "lightbulb.fill", "battery.100"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Name", text: $itemName)
                    
                    Picker("Category", selection: $itemCategory) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                    
                    Stepper("Quantity: \(itemQuantity)", value: $itemQuantity, in: 1...100)
                    
                    TextField("Location", text: $itemLocation)
                }
                
                Section(header: Text("Icon")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(icons, id: \.self) { icon in
                                ZStack {
                                    Circle()
                                        .fill(itemIcon == icon ? Color.blue : Color(.systemGray5))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(itemIcon == icon ? .white : .primary)
                                }
                                .onTapGesture {
                                    itemIcon = icon
                                }
                            }
                        }
                        .padding(.vertical, 10)
                    }
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newItem = InventoryItem(
                            name: itemName,
                            category: itemCategory,
                            quantity: itemQuantity,
                            location: itemLocation,
                            iconName: itemIcon
                        )
                        onSave(newItem)
                        isPresented = false
                    }
                    .disabled(itemName.isEmpty || itemLocation.isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Inventory View
struct EditInventoryView: View {
    @Binding var isPresented: Bool
    let item: InventoryItem
    var onSave: (InventoryItem) -> Void
    
    @State private var itemName: String
    @State private var itemCategory: String
    @State private var itemQuantity: Int
    @State private var itemLocation: String
    @State private var itemIcon: String
    
    let categories = ["Kitchen", "Bathroom", "Garage", "Living Room", "Bedroom", "Other"]
    let icons = ["box.fill", "doc.fill", "drop.fill", "scroll.fill", "hand.raised.fill", "wrench.fill", "lightbulb.fill", "battery.100"]
    
    init(isPresented: Binding<Bool>, item: InventoryItem, onSave: @escaping (InventoryItem) -> Void) {
        self._isPresented = isPresented
        self.item = item
        self.onSave = onSave
        
        // Initialize state variables with the item's values
        self._itemName = State(initialValue: item.name)
        self._itemCategory = State(initialValue: item.category)
        self._itemQuantity = State(initialValue: item.quantity)
        self._itemLocation = State(initialValue: item.location)
        self._itemIcon = State(initialValue: item.iconName)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Name", text: $itemName)
                    
                    Picker("Category", selection: $itemCategory) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                    
                    Stepper("Quantity: \(itemQuantity)", value: $itemQuantity, in: 1...100)
                    
                    TextField("Location", text: $itemLocation)
                }
                
                Section(header: Text("Icon")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(icons, id: \.self) { icon in
                                ZStack {
                                    Circle()
                                        .fill(itemIcon == icon ? Color.blue : Color(.systemGray5))
                                        .frame(width: 50, height: 50)
                                    
                                    Image(systemName: icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(itemIcon == icon ? .white : .primary)
                                }
                                .onTapGesture {
                                    itemIcon = icon
                                }
                            }
                        }
                        .padding(.vertical, 10)
                    }
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // Create a new item with updated properties
                        let updatedItem = InventoryItem(
                            name: itemName,
                            category: itemCategory,
                            quantity: itemQuantity,
                            location: itemLocation,
                            iconName: itemIcon
                        )
                        onSave(updatedItem)
                        isPresented = false
                    }
                    .disabled(itemName.isEmpty || itemLocation.isEmpty)
                }
            }
        }
    }
}

#Preview {
    InventoryView()
}
