//
//  SystemSheet.swift
//  NightGard
//
//  System Operations Sheet
//

import SwiftUI
import SwiftData

struct SystemSheet: View {
    @State private var showingSysopLogs = false
    @State private var showingSystemConfig = false
    @State private var showingStatistics = false
    @State private var showingBackup = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SheetButton(title: "View Sysop Logs") {
                showingSysopLogs = true
            }
            
            SheetButton(title: "System Configuration") {
                showingSystemConfig = true
            }
            
            SheetButton(title: "System Statistics") {
                showingStatistics = true
            }
            
            SheetButton(title: "Backup & Restore") {
                showingBackup = true
            }
            
            SheetButton(title: "Database Maintenance") {
                // TODO: Database maintenance tools
            }
            
            Divider()
                .padding(.vertical, 4)
            
            SheetButton(title: "Shutdown System") {
                // TODO: Shutdown confirmation
            }
        }
        .sheet(isPresented: $showingSysopLogs) {
            SysopLogsView()
        }
        .sheet(isPresented: $showingSystemConfig) {
            SystemConfigView()
        }
        .sheet(isPresented: $showingStatistics) {
            SystemStatisticsView()
        }
        .sheet(isPresented: $showingBackup) {
            BackupRestoreView()
        }
    }
}

// MARK: - Sysop Logs View

struct SysopLogsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SysopLogEntry.timestamp, order: .reverse) private var logs: [SysopLogEntry]
    
    @State private var selectedCategory: LogCategory?
    @State private var searchText = ""
    
    var filteredLogs: [SysopLogEntry] {
        var result = logs
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category.rawValue }
        }
        
        if !searchText.isEmpty {
            result = result.filter { log in
                log.message.localizedCaseInsensitiveContains(searchText) ||
                (log.username?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        return result
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        FilterButton(title: "All", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        
                        ForEach([LogCategory.user, .file, .message, .session, .sysop, .system], id: \.self) { category in
                            FilterButton(title: category.rawValue, isSelected: selectedCategory == category) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search logs...", text: $searchText)
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
                
                // Logs list
                List(filteredLogs) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(log.level)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(levelColor(log.level))
                                .cornerRadius(4)
                            
                            Text(log.category)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text(log.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(log.message)
                            .font(.caption)
                        
                        if let username = log.username {
                            Text("User: \(username)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        if let details = log.details {
                            Text(details)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Sysop Logs")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func levelColor(_ level: String) -> Color {
        switch level {
        case "ERROR": return .red
        case "WARNING": return .orange
        case "SECURITY": return .purple
        case "SYSTEM": return .blue
        default: return .gray
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - System Config View

struct SystemConfigView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var boardName = "NightGard"
    @State private var sysopName = "Sysop"
    @State private var allowSelfRegistration = true
    @State private var verificationMethod = "PIN"
    @State private var allowMultipleAccountsPerEmail = false
    @State private var newUserLevel = 10
    @State private var verifiedUserLevel = 25
    
    var body: some View {
        NavigationView {
            Form {
                Section("Board Information") {
                    TextField("Board Name", text: $boardName)
                    TextField("Sysop Name", text: $sysopName)
                }
                
                Section("User Registration") {
                    Toggle("Allow Self-Registration", isOn: $allowSelfRegistration)
                    
                    Picker("Email Verification", selection: $verificationMethod) {
                        Text("Click Link").tag("Link")
                        Text("Enter PIN").tag("PIN")
                    }
                    
                    Toggle("Multiple Accounts per Email", isOn: $allowMultipleAccountsPerEmail)
                }
                
                Section("Security Levels") {
                    Stepper("New User Level: \(newUserLevel)", value: $newUserLevel, in: 1...100)
                    Stepper("Verified User Level: \(verifiedUserLevel)", value: $verifiedUserLevel, in: 1...100)
                }
                
                Section("System") {
                    Button("Reset to Defaults") {
                        // TODO: Reset configuration
                    }
                }
            }
            .navigationTitle("System Configuration")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // TODO: Save configuration
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - System Statistics View

struct SystemStatisticsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var stats: SystemStats {
        SystemOperations.getSystemStats(context: modelContext)
    }
    
    var body: some View {
        NavigationView {
            List {
                Section("Users") {
                    LabeledContent("Total Users", value: "\(stats.totalUsers)")
                    LabeledContent("Active Sessions", value: "\(stats.activeSessions)")
                }
                
                Section("Content") {
                    LabeledContent("Total Messages", value: "\(stats.totalMessages)")
                    LabeledContent("Total Files", value: "\(stats.totalFiles)")
                }
                
                Section("System") {
                    LabeledContent("Uptime", value: "TODO")
                    LabeledContent("Total Calls", value: "TODO")
                    LabeledContent("Database Size", value: "TODO")
                }
            }
            .navigationTitle("System Statistics")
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

// MARK: - Backup & Restore View

struct BackupRestoreView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Backup") {
                    Button("Create Backup Now") {
                        // TODO: Create backup
                    }
                    
                    Button("Schedule Automatic Backups") {
                        // TODO: Schedule backups
                    }
                }
                
                Section("Restore") {
                    Button("Restore from Backup") {
                        // TODO: Restore from backup
                    }
                }
                
                Section("Recent Backups") {
                    Text("No backups available")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Backup & Restore")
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

#Preview {
    SystemSheet()
        .modelContainer(for: [User.self, SysopLogEntry.self])
}
