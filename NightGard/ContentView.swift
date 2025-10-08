//
//  ContentView.swift
//  NightGard
//
//  Sysop Console - Main Dashboard
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var serverRunning = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("NightGard BBS")
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .foregroundStyle(.green)
            
            Text("Sysop Console - TEST MODE")
                .font(.title2)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            GroupBox("Users") {
                if users.isEmpty {
                    Text("No users yet")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 100)
                } else {
                    List(users, id: \.username) { user in
                        VStack(alignment: .leading) {
                            Text(user.username)
                                .font(.headline)
                            Text("Security Level: \(user.securityLevel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            
            Spacer()
            
            Button("Add Test User") {
                addTestUser()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear(perform: seedDataIfNeeded)
    }
    
    func addTestUser() {
        let newUser = User(
            username: "TestUser\(users.count + 1)",
            passwordHash: "test",
            securityLevel: 10
        )
        modelContext.insert(newUser)
        try? modelContext.save()
    }
    
    func seedDataIfNeeded() {
        guard users.isEmpty else { return }
        
        print("📦 Seeding initial user data...")
        
        let sysop = User(
            username: "Sysop",
            passwordHash: "changeme",
            securityLevel: 255
        )
        sysop.realName = "System Operator"
        modelContext.insert(sysop)
        
        try? modelContext.save()
        print("✅ Sysop user created")
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [User.self], inMemory: true)
}
