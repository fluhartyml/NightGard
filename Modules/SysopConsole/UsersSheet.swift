//
//  UsersSheet.swift
//  NightGard
//
//  All Users Management Sheet
//

import SwiftUI
import SwiftData

struct UsersSheet: View {
    @State private var showingUserDirectory = false
    @State private var showingNewUser = false
    @State private var showingAccessLevels = false
    @State private var showingBanList = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SheetButton(title: "View User Directory") {
                showingUserDirectory = true
            }
            
            SheetButton(title: "Add New User") {
                showingNewUser = true
            }
            
            SheetButton(title: "Manage Access Levels") {
                showingAccessLevels = true
            }
            
            SheetButton(title: "Email Ban List") {
                showingBanList = true
            }
            
            SheetButton(title: "User Statistics") {
                // TODO: Show aggregate user stats
            }
            
            SheetButton(title: "Batch Operations") {
                // TODO: Batch user operations
            }
        }
        .sheet(isPresented: $showingUserDirectory) {
            UserDirectoryView()
        }
        .sheet(isPresented: $showingNewUser) {
            NewUserView()
        }
        .sheet(isPresented: $showingAccessLevels) {
            AccessLevelsHelpView()
        }
        .sheet(isPresented: $showingBanList) {
            EmailBanListView()
        }
    }
}

// MARK: - Access Levels Help View

struct AccessLevelsHelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Standard Levels") {
                    ForEach([SecurityLevel.newUser, .verifiedUser, .powerUser, .moderator, .administrator, .god], id: \.self) { level in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(level.emoji) Level \(level.rawValue) - \(level.displayName)")
                                .font(.headline)
                            
                            Text(level.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(level.restrictions)
                                .font(.caption2)
                                .foregroundColor(.red.opacity(0.8))
                                .padding(.top, 2)
                            
                            if !level.canLoginRemotely {
                                Label("LOCAL LOGIN ONLY", systemImage: "lock.fill")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section("Permission Flags") {
                    ForEach(PermissionFlag.allCases, id: \.self) { flag in
                        HStack {
                            Text(flag.emoji)
                            Text(flag.rawValue)
                                .font(.caption)
                        }
                    }
                }
                
                Section("Custom Levels") {
                    Text("You can set any level from 1-254 for custom access control. Combine with permission flags for fine-grained control.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Access Levels Reference")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Email Ban List View (Placeholder)

struct EmailBanListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var bannedEmails: [String] = []
    @State private var newEmail = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // Add email field
                HStack {
                    TextField("Email to ban", text: $newEmail)
                        .textFieldStyle(.roundedBorder)
                    
                    Button("Add") {
                        if !newEmail.isEmpty {
                            bannedEmails.append(newEmail)
                            newEmail = ""
                        }
                    }
                    .disabled(newEmail.isEmpty)
                }
                .padding()
                
                // Banned list
                List {
                    ForEach(bannedEmails, id: \.self) { email in
                        HStack {
                            Text(email)
                            Spacer()
                            Button(action: {
                                bannedEmails.removeAll { $0 == email }
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                if bannedEmails.isEmpty {
                    Spacer()
                    Text("No banned emails")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
            .navigationTitle("Email Ban List")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        // TODO: Save to database
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - New User View (Placeholder)

struct NewUserView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("New User Registration")
                    .font(.title)
                
                Text("Full implementation coming in NewUser.swift")
                    .foregroundColor(.secondary)
                    .padding()
                
                Spacer()
            }
            .padding()
            .navigationTitle("Add New User")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    UsersSheet()
        .modelContainer(for: User.self)
}
