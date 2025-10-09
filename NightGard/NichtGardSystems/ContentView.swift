//
//  ContentView.swift
//  NightGard
//
//  Main Sysop Console and Waiting For Caller Screen
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var boardName = "NightGard"
    @State private var systemStatus = "Waiting For Caller"
    @State private var currentTab = "User"
    
    var body: some View {
        HStack(spacing: 0) {
            // Main console area
            VStack {
                VStack(spacing: 8) {
                    Text(boardName)
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                    
                    Text("Sysop Console")
                        .font(.system(size: 20, design: .monospaced))
                        .foregroundColor(.green.opacity(0.7))
                    
                    Text(systemStatus)
                        .font(.system(size: 16, design: .monospaced))
                        .foregroundColor(.yellow)
                        .padding(.top, 4)
                }
                .padding(.top, 40)
                
                Spacer()
                
                Button(action: {
                    localLogin()
                }) {
                    Text("Local Login")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(width: 300, height: 80)
                        .background(Color.green)
                        .cornerRadius(8)
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(Color.black)
            
            // Tabbed sheets sidebar
            VStack(alignment: .leading, spacing: 0) {
                Text(currentTab)
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.2))
                
                // Tab buttons
                HStack(spacing: 0) {
                    TabButton(title: "User", isSelected: currentTab == "User") {
                        currentTab = "User"
                    }
                    TabButton(title: "All Users", isSelected: currentTab == "All Users") {
                        currentTab = "All Users"
                    }
                    TabButton(title: "System", isSelected: currentTab == "System") {
                        currentTab = "System"
                    }
                    TabButton(title: "Content", isSelected: currentTab == "Content") {
                        currentTab = "Content"
                    }
                }
                
                Divider()
                
                // Sheet content based on selected tab
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        switch currentTab {
                        case "User":
                            UserSheet()
                        case "All Users":
                            UsersSheet()
                        case "System":
                            SystemSheet()
                        case "Content":
                            ContentSheet()
                        default:
                            EmptyView()
                        }
                    }
                    .padding()
                }
                
                Spacer()
            }
            .frame(width: 250)
            .background(Color.gray.opacity(0.1))
        }
    }
    
    private func localLogin() {
        systemStatus = "OFFLINE - Local Login"
    }
}

// MARK: - Tab Button Component

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(isSelected ? Color.blue.opacity(0.3) : Color.clear)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sheet Button Component

struct SheetButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(.body, design: .monospaced))
                Spacer()
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self, Message.self, FileArea.self, NightGardFile.self, NightGardBulletin.self, NightGardMenu.self, NightGardMenuItem.self])
}