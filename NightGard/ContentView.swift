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
    @State private var currentHotKeyCategory = "Users"
    
    var body: some View {
        HStack(spacing: 0) {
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
            
            VStack(alignment: .leading, spacing: 0) {
                Text(currentHotKeyCategory)
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.2))
                
                HStack(spacing: 0) {
                    CategoryButton(title: "Users", isSelected: currentHotKeyCategory == "Users") {
                        currentHotKeyCategory = "Users"
                    }
                    CategoryButton(title: "System", isSelected: currentHotKeyCategory == "System") {
                        currentHotKeyCategory = "System"
                    }
                    CategoryButton(title: "Content", isSelected: currentHotKeyCategory == "Content") {
                        currentHotKeyCategory = "Content"
                    }
                }
                
                Divider()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        if currentHotKeyCategory == "Users" {
                            HotKeyButton(title: "Edit User") { }
                            HotKeyButton(title: "Modify Access Levels") { }
                            HotKeyButton(title: "View User List") { }
                            HotKeyButton(title: "Add New User") { }
                        } else if currentHotKeyCategory == "System" {
                            HotKeyButton(title: "View Logs") { }
                            HotKeyButton(title: "System Config") { }
                            HotKeyButton(title: "Statistics") { }
                        } else if currentHotKeyCategory == "Content" {
                            HotKeyButton(title: "Edit Bulletins") { }
                            HotKeyButton(title: "Manage File Areas") { }
                            HotKeyButton(title: "Message Areas") { }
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

struct CategoryButton: View {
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

struct HotKeyButton: View {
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
