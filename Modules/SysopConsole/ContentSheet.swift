//
//  ContentSheet.swift
//  NightGard
//
//  Content Management Sheet
//

import SwiftUI
import SwiftData

struct ContentSheet: View {
    @State private var showingBulletins = false
    @State private var showingFileAreas = false
    @State private var showingMessageAreas = false
    @State private var showingMenus = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SheetButton(title: "Manage Bulletins") {
                showingBulletins = true
            }
            
            SheetButton(title: "Manage File Areas") {
                showingFileAreas = true
            }
            
            SheetButton(title: "Manage Message Areas") {
                showingMessageAreas = true
            }
            
            SheetButton(title: "Menu Editor") {
                showingMenus = true
            }
            
            SheetButton(title: "ANSI Art Gallery") {
                // TODO: ANSI art management
            }
        }
        .sheet(isPresented: $showingBulletins) {
            BulletinsView()
        }
        .sheet(isPresented: $showingFileAreas) {
            FileAreasView()
        }
        .sheet(isPresented: $showingMessageAreas) {
            MessageAreasView()
        }
        .sheet(isPresented: $showingMenus) {
            MenusView()
        }
    }
}

// MARK: - Bulletins View

struct BulletinsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \NightGardBulletin.bulletinNumber) private var bulletins: [NightGardBulletin]
    
    @State private var showingNewBulletin = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(bulletins) { bulletin in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Bulletin \(bulletin.bulletinNumber)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            if bulletin.displayOnLogin {
                                Image(systemName: "bell.fill")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                            }
                            
                            Spacer()
                            
                            Text("Level \(bulletin.minimumSecurityLevel)+")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(bulletin.title)
                            .font(.headline)
                        
                        Text(bulletin.content.prefix(100))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete(perform: deleteBulletins)
            }
            .navigationTitle("Bulletins")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingNewBulletin = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewBulletin) {
            NewBulletinView()
        }
    }
    
    private func deleteBulletins(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(bulletins[index])
        }
    }
}

struct NewBulletinView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var bulletinNumber = 1
    @State private var title = ""
    @State private var content = ""
    @State private var minimumLevel = 10
    @State private var displayOnLogin = false
    
    var sysop: User? {
        users.first { $0.securityLevel >= 250 }
    }
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Bulletin Number", value: $bulletinNumber, format: .number)
                TextField("Title", text: $title)
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
                
                Section("Display") {
                    Stepper("Minimum Level: \(minimumLevel)", value: $minimumLevel, in: 0...255)
                    Toggle("Show on Login", isOn: $displayOnLogin)
                }
            }
            .navigationTitle("New Bulletin")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveBulletin()
                        dismiss()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                }
            }
        }
    }
    
    private func saveBulletin() {
        guard let author = sysop else { return }
        
        let bulletin = NightGardBulletin(
            bulletinNumber: bulletinNumber,
            title: title,
            content: content,
            author: author,
            minimumSecurityLevel: minimumLevel,
            displayOnLogin: displayOnLogin
        )
        
        modelContext.insert(bulletin)
        try? modelContext.save()
    }
}

// MARK: - File Areas View

struct FileAreasView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FileArea.name) private var fileAreas: [FileArea]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(fileAreas) { area in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(area.name)
                            .font(.headline)
                        
                        Text(area.areaDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Label("\(area.fileCount) files", systemImage: "doc")
                            Spacer()
                            Text("Level \(area.minimumSecurityLevel)+")
                        }
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("File Areas")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {}) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Message Areas View

struct MessageAreasView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MessageArea.name) private var messageAreas: [MessageArea]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(messageAreas) { area in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(area.name)
                                .font(.headline)
                            
                            Spacer()
                            
                            Text(area.areaType.uppercased())
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(4)
                        }
                        
                        Text(area.areaDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Label("\(area.messageCount) messages", systemImage: "message")
                            Spacer()
                            Text("Level \(area.minimumSecurityLevel)+")
                        }
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Message Areas")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {}) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Menus View

struct MenusView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \NightGardMenu.menuName) private var menus: [NightGardMenu]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(menus) { menu in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(menu.menuName)
                            .font(.headline)
                        
                        if let ansi = menu.ansiFile {
                            Label(ansi, systemImage: "doc.text")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Timeout: \(menu.timeoutSeconds)s")
                            Spacer()
                            Text("Level \(menu.minimumSecurityLevel)+")
                        }
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Menus")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {}) {
                        Image(systemName: "plus")
                    }
                }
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
    ContentSheet()
        .modelContainer(for: [NightGardBulletin.self, FileArea.self, MessageArea.self, NightGardMenu.self])
}
