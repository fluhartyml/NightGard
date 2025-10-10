//
//  ContentView.swift
//  NightGard
//
//  Main Sysop Console with dynamic content display and collapsible sheet navigation
//

import SwiftUI

struct ContentView: View {
    @State private var sheetsExpanded = true
    @State private var selectedContent: ContentType? = nil
    @State private var currentTime = Date()
    @State private var uptime: TimeInterval = 0
    
    // Matrix green color
    private let matrixGreen = Color(red: 0, green: 1, blue: 0.4)
    private let cautionYellow = Color(red: 1, green: 0.9, blue: 0)
    private let cautionRed = Color(red: 1, green: 0, blue: 0)
    
    enum ContentType {
        case editUser
        case newUser
        case viewAllUsers
        case viewSysopLogs
        case manageBulletins
    }
    
    enum SheetCategory: String, CaseIterable {
        case user = "User"
        case allUsers = "All Users"
        case system = "System"
        case content = "Content"
        
        var icon: String {
            switch self {
            case .user: return "person.circle.fill"
            case .allUsers: return "person.3.fill"
            case .system: return "chart.bar.fill"
            case .content: return "doc.text.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .user: return .blue
            case .allUsers: return .green
            case .system: return .orange
            case .content: return .purple
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Main Content Area
            mainContentArea
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Right Side - Sheets or Icons
            if sheetsExpanded {
                expandedSheetsView
                    .frame(width: 280)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                collapsedIconsView
                    .frame(width: 60)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .animation(.easeInOut(duration: 0.3), value: sheetsExpanded)
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                currentTime = Date()
                uptime += 1
            }
        }
    }
    
    // MARK: - Main Content Area
    
    @ViewBuilder
    private var mainContentArea: some View {
        if let content = selectedContent {
            displayContent(for: content)
        } else {
            defaultWaitingScreen
        }
    }
    
    private var defaultWaitingScreen: some View {
        HStack(spacing: 0) {
            // Left caution stripe
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    ForEach(0..<Int(geometry.size.height / 80) + 1, id: \.self) { _ in
                        Rectangle()
                            .fill(cautionYellow)
                            .frame(width: 8, height: 40)
                        Rectangle()
                            .fill(cautionRed)
                            .frame(width: 8, height: 40)
                    }
                }
            }
            .frame(width: 8)
            
            // Main content area
            ZStack {
                // Black CRT screen background
                Color.black
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Constrained terminal window
                    VStack(spacing: 30) {
                        // Phone icon
                        Image(systemName: "phone.connection")
                            .font(.system(size: 60))
                            .foregroundColor(matrixGreen)
                            .symbolEffect(.pulse)
                        
                        // Main title
                        Text("[ WAITING FOR CALLER ]")
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .foregroundColor(matrixGreen)
                        
                        // Status message
                        Text(">> NO ACTIVE CONNECTIONS <<")
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundColor(matrixGreen.opacity(0.7))
                            .padding(.bottom, 20)
                        
                        // Time and Uptime display
                        HStack(spacing: 40) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("SYSTEM TIME:")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(matrixGreen.opacity(0.8))
                                Text(formatTime(currentTime))
                                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                                    .foregroundColor(matrixGreen)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("UPTIME:")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(matrixGreen.opacity(0.8))
                                Text(formatUptime(uptime))
                                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                                    .foregroundColor(matrixGreen)
                            }
                        }
                        .padding(.bottom, 20)
                        
                        // Login button
                        Button("[ LOCAL LOGIN ]") {
                            // Handle local login
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(matrixGreen)
                        .foregroundColor(.black)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .controlSize(.large)
                    }
                    .frame(maxWidth: 600)
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Right caution stripe
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    ForEach(0..<Int(geometry.size.height / 80) + 1, id: \.self) { _ in
                        Rectangle()
                            .fill(cautionRed)
                            .frame(width: 8, height: 40)
                        Rectangle()
                            .fill(cautionYellow)
                            .frame(width: 8, height: 40)
                    }
                }
            }
            .frame(width: 8)
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
    
    private func formatUptime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
    
    @ViewBuilder
    private func displayContent(for type: ContentType) -> some View {
        switch type {
        case .editUser:
            EditUserView()
        case .newUser:
            NewUserView()
        case .viewAllUsers:
            UserDirectoryView()
        case .viewSysopLogs:
            SysopLogsView()
        case .manageBulletins:
            BulletinsView()
        }
    }
    
    // MARK: - Expanded Sheets View
    
    private var expandedSheetsView: some View {
        VStack(spacing: 0) {
            // User Sheet
            SheetSection(
                title: "User",
                icon: SheetCategory.user.icon,
                color: SheetCategory.user.color
            ) {
                SheetButton(title: "Edit User Info") {
                    selectContent(.editUser)
                }
                SheetButton(title: "New User") {
                    selectContent(.newUser)
                }
            }
            
            Divider()
            
            // All Users Sheet
            SheetSection(
                title: "All Users",
                icon: SheetCategory.allUsers.icon,
                color: SheetCategory.allUsers.color
            ) {
                SheetButton(title: "View User Directory") {
                    selectContent(.viewAllUsers)
                }
            }
            
            Divider()
            
            // System Sheet
            SheetSection(
                title: "System",
                icon: SheetCategory.system.icon,
                color: SheetCategory.system.color
            ) {
                SheetButton(title: "View Sysop Logs") {
                    selectContent(.viewSysopLogs)
                }
            }
            
            Divider()
            
            // Content Sheet
            SheetSection(
                title: "Content",
                icon: SheetCategory.content.icon,
                color: SheetCategory.content.color
            ) {
                SheetButton(title: "Manage Bulletins") {
                    selectContent(.manageBulletins)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 12)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    // MARK: - Collapsed Icons View
    
    private var collapsedIconsView: some View {
        VStack(spacing: 20) {
            // Navigation icons
            ForEach(SheetCategory.allCases, id: \.self) { category in
                IconButton(
                    category: category,
                    isActive: isActiveCategory(category)
                ) {
                    withAnimation {
                        sheetsExpanded = true
                    }
                }
            }
            
            Spacer()
            
            // Home button (phone icon)
            Divider()
                .padding(.horizontal, 8)
            
            Button(action: {
                withAnimation {
                    selectedContent = nil
                    sheetsExpanded = true
                }
            }) {
                Image(systemName: "phone.connection.fill")
                    .font(.system(size: 24))
                    .foregroundColor(matrixGreen)
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedContent == nil ? matrixGreen.opacity(0.15) : Color.clear)
                    )
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                if hovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
            }
            .padding(.bottom, 12)
        }
        .padding(.vertical, 20)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    private func isActiveCategory(_ category: SheetCategory) -> Bool {
        guard let content = selectedContent else { return false }
        
        switch category {
        case .user:
            return content == .editUser || content == .newUser
        case .allUsers:
            return content == .viewAllUsers
        case .system:
            return content == .viewSysopLogs
        case .content:
            return content == .manageBulletins
        }
    }
    
    private func selectContent(_ content: ContentType) {
        selectedContent = content
        withAnimation {
            sheetsExpanded = false
        }
    }
}

// MARK: - Supporting Views

struct SheetSection<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: Content
    
    // Matrix green for sheets
    private let matrixGreen = Color(red: 0, green: 1, blue: 0.4)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 16))
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(matrixGreen)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            
            content
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
        }
    }
}

struct SheetButton: View {
    let title: String
    let action: () -> Void
    
    // Matrix green for sheets
    private let matrixGreen = Color(red: 0, green: 1, blue: 0.4)
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(matrixGreen.opacity(0.8))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundColor(matrixGreen.opacity(0.6))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.black.opacity(0.3))
        )
        .onHover { hovering in
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
    }
}

struct IconButton: View {
    let category: ContentView.SheetCategory
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: category.icon)
                .font(.system(size: 24))
                .foregroundColor(isActive ? category.color : .secondary)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isActive ? category.color.opacity(0.15) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 320, height: 240)
}
