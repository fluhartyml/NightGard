//
//  UserSheet.swift
//  NightGard
//
//  Individual User Management Sheet
//

import SwiftUI
import SwiftData

struct UserSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var selectedUser: User?
    @State private var showingUserPicker = false
    @State private var showingEditView = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let user = selectedUser {
                // User selected - show actions
                Text("Selected: \(user.username)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 4)
                
                SheetButton(title: "Edit User Info") {
                    showingEditView = true
                }
                
                SheetButton(title: "View Activity Log") {
                    // TODO: Show user activity
                }
                
                SheetButton(title: "View Statistics") {
                    // TODO: Show user stats
                }
                
                SheetButton(title: "Send Message") {
                    // TODO: Send message to user
                }
                
                SheetButton(title: "Change Password") {
                    // TODO: Password change
                }
                
                Divider()
                    .padding(.vertical, 4)
                
                SheetButton(title: "Select Different User") {
                    showingUserPicker = true
                }
            } else {
                // No user selected
                Text("No user selected")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 4)
                
                SheetButton(title: "Select User") {
                    showingUserPicker = true
                }
            }
        }
        .sheet(isPresented: $showingUserPicker) {
            UserPickerView(selectedUser: $selectedUser)
        }
        .sheet(isPresented: $showingEditView) {
            if let user = selectedUser {
                UserEditView(user: user)
            }
        }
    }
}

// MARK: - User Picker

struct UserPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var users: [User]
    @Binding var selectedUser: User?
    
    @State private var searchText = ""
    
    var filteredUsers: [User] {
        if searchText.isEmpty {
            return users.sorted { $0.username < $1.username }
        }
        return users.filter { user in
            user.username.localizedCaseInsensitiveContains(searchText) ||
            (user.realName?.localizedCaseInsensitiveContains(searchText) ?? false)
        }.sorted { $0.username < $1.username }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search users...", text: $searchText)
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding()
                
                // User list
                List(filteredUsers) { user in
                    Button(action: {
                        selectedUser = user
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(user.username)
                                    .font(.headline)
                                if let realName = user.realName {
                                    Text(realName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            Text(SecurityLevelDisplay.formatLevel(user.securityLevel))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Select User")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - User Edit View

struct UserEditView: View {
    @Environment(\.dismiss) private var dismiss
    let user: User
    
    @State private var username: String
    @State private var realName: String
    @State private var email: String
    @State private var securityLevel: Int
    @State private var isActive: Bool
    @State private var isBanned: Bool
    
    init(user: User) {
        self.user = user
        _username = State(initialValue: user.username)
        _realName = State(initialValue: user.realName ?? "")
        _email = State(initialValue: user.email ?? "")
        _securityLevel = State(initialValue: user.securityLevel)
        _isActive = State(initialValue: user.isActive)
        _isBanned = State(initialValue: user.isBanned)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Account Info") {
                    TextField("Username", text: $username)
                    TextField("Real Name", text: $realName)
                    TextField("Email", text: $email)
                }
                
                Section("Security") {
                    Picker("Security Level", selection: $securityLevel) {
                        ForEach([10, 25, 100, 150, 250, 255], id: \.self) { level in
                            Text(SecurityLevelDisplay.formatLevel(level))
                                .tag(level)
                        }
                    }
                    
                    Text(SecurityLevelDisplay.getLevelDescription(securityLevel))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section("Status") {
                    Toggle("Active Account", isOn: $isActive)
                    Toggle("Banned", isOn: $isBanned)
                }
                
                Section("Statistics") {
                    LabeledContent("Total Calls", value: "\(user.totalCalls)")
                    LabeledContent("Messages Posted", value: "\(user.totalMessages)")
                    LabeledContent("Files Uploaded", value: "\(user.totalUploads)")
                    LabeledContent("Files Downloaded", value: "\(user.totalDownloads)")
                }
            }
            .navigationTitle("Edit User")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveChanges() {
        user.username = username
        user.realName = realName.isEmpty ? nil : realName
        user.email = email.isEmpty ? nil : email
        user.securityLevel = securityLevel
        user.isActive = isActive
        user.isBanned = isBanned
        
        try? user.modelContext?.save()
    }
}

#Preview {
    UserSheet()
        .modelContainer(for: User.self)
}
