//
//  SettingsView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

struct SettingsView: View {
    // User preferences
    @State private var enableNotifications = true
    @State private var showingClearAlert = false
    @State private var clearing = false
    
    // App information
    let appVersion = "1.0.0"
    
    var body: some View {
        NavigationView {
            List {
                // Preferences Section
                Section(header: Text("PREFERENCES").font(.caption).foregroundColor(.secondary)) {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24, height: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Push Notifications")
                                .font(.system(size: 16))
                        }
                        .padding(.leading, 8)
                        
                        Spacer()
                        
                        Toggle("", isOn: $enableNotifications)
                            .toggleStyle(SwitchToggleStyle(tint: .blue))
                    }
                    .padding(.vertical, 8)
                }
                .listRowBackground(Color.white)
                
                // Data & Storage Section
                Section(header: Text("DATA & STORAGE").font(.caption).foregroundColor(.secondary)) {
                    Button(action: {
                        showingClearAlert = true
                    }) {
                        HStack(alignment: .top) {
                            Image(systemName: "trash.fill")
                                .foregroundColor(.red)
                                .frame(width: 24, height: 24)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Clear All Data")
                                    .foregroundColor(.red)
                                    .font(.system(size: 16))
                                
                                Text("Removes all tasks, inventory, and settings from this device.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            .padding(.leading, 8)
                            
                            Spacer()
                        }
                    }
                    .disabled(clearing)
                    .padding(.vertical, 4)
                }
                .listRowBackground(Color.white)
                
                // About Section
                Section(header: Text("ABOUT").font(.caption).foregroundColor(.secondary)) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24, height: 24)
                        
                        Text("App Version")
                            .font(.system(size: 16))
                            .padding(.leading, 8)
                        
                        Spacer()
                        
                        Text(appVersion)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                    
                    Link(destination: URL(string: "mailto:hello@homehero.app")!) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.green)
                                .frame(width: 24, height: 24)
                            
                            Text("Contact & Feedback")
                                .foregroundColor(.primary)
                                .font(.system(size: 16))
                                .padding(.leading, 8)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                    
                    HStack(alignment: .center) {
                        Image(systemName: "shield.checkmark.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24, height: 24)
                        
                        Text("Privacy: No data is collected. All info stays on your device.")
                            .font(.system(size: 14))
                            .foregroundColor(.blue)
                            .padding(.leading, 8)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 12)
                    .listRowBackground(Color.blue.opacity(0.1))
                }
                .listRowBackground(Color.white)
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear All Data", isPresented: $showingClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    clearing = true
                    // Simulate clearing data
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        clearing = false
                        // In a real app, we would clear UserDefaults, CoreData, etc.
                    }
                }
            } message: {
                Text("This will remove all your tasks, inventory, and settings. This cannot be undone. Continue?")
            }
            .overlay(Group {
                if clearing {
                    ZStack {
                        Color.black.opacity(0.4)
                            .edgesIgnoringSafeArea(.all)
                        
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                            
                            Text("Clearing data...")
                                .foregroundColor(.white)
                        }
                        .padding(24)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                    }
                }
            })
        }
    }
}

#Preview {
    SettingsView()
}
