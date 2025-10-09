//
//  UserDirectory.swift
//  NightGard
//
//  Community Directory with Contact Card Sharing
//

import SwiftUI
import SwiftData
import Contacts
import ContactsUI
import AppKit

// MARK: - Contact Privacy Levels

enum ContactSharingLevel: String, Codable {
    case privateUser = "Private"           // BBS account only, no sharing
    case sysopOnly = "Sysop Only"         // Only Sysop has contact
    case communityShared = "Community"     // Shared with all community members
}

// MARK: - Contact Integration Manager

class ContactManager {
    static let shared = ContactManager()
    private let store = CNContactStore()
    
    // NightGard Community group identifier
    private let nightGardGroupName = "NightGard Community"
    
    // MARK: - Request Access
    
    func requestAccess() async -> Bool {
        do {
            return try await store.requestAccess(for: .contacts)
        } catch {
            print("Contact access denied: \(error)")
            return false
        }
    }
    
    // MARK: - Group Management
    
    func createNightGardGroup() -> CNGroup? {
        let group = CNMutableGroup()
        group.name = nightGardGroupName
        
        let saveRequest = CNSaveRequest()
        saveRequest.add(group, toContainerWithIdentifier: nil)
        
        do {
            try store.execute(saveRequest)
            return group
        } catch {
            print("Failed to create NightGard group: \(error)")
            return nil
        }
    }
    
    func getNightGardGroup() -> CNGroup? {
        do {
            let groups = try store.groups(matching: nil)
            return groups.first { $0.name == nightGardGroupName }
        } catch {
            print("Failed to fetch groups: \(error)")
            return nil
        }
    }
    
    func getOrCreateNightGardGroup() -> CNGroup? {
        if let existing = getNightGardGroup() {
            return existing
        }
        return createNightGardGroup()
    }
    
    // MARK: - Contact Operations
    
    func createContact(for user: User, sharingLevel: ContactSharingLevel) -> CNContact? {
        let contact = CNMutableContact()
        
        // Basic info
        contact.givenName = user.realName ?? user.username
        contact.nickname = user.username
        
        if let email = user.email {
            let emailAddress = CNLabeledValue(label: CNLabelHome, value: email as NSString)
            contact.emailAddresses = [emailAddress]
        }
        
        // Add to NightGard group if community shared
        if sharingLevel == .communityShared || sharingLevel == .sysopOnly {
            let saveRequest = CNSaveRequest()
            saveRequest.add(contact, toContainerWithIdentifier: nil)
            
            if let group = getOrCreateNightGardGroup() {
                saveRequest.addMember(contact, to: group)
            }
            
            do {
                try store.execute(saveRequest)
                return contact
            } catch {
                print("Failed to save contact: \(error)")
                return nil
            }
        }
        
        return contact
    }
    
    func getContact(identifier: String) -> CNContact? {
        let keys = [
            CNContactGivenNameKey,
            CNContactFamilyNameKey,
            CNContactNicknameKey,
            CNContactEmailAddressesKey,
            CNContactPhoneNumbersKey,
            CNContactImageDataKey,
            CNContactThumbnailImageDataKey
        ] as [CNKeyDescriptor]
        
        do {
            return try store.unifiedContact(withIdentifier: identifier, keysToFetch: keys)
        } catch {
            print("Failed to fetch contact: \(error)")
            return nil
        }
    }
    
    func deleteContact(identifier: String) {
        guard let contact = getContact(identifier: identifier) else { return }
        
        let mutableContact = contact.mutableCopy() as! CNMutableContact
        let saveRequest = CNSaveRequest()
        saveRequest.delete(mutableContact)
        
        do {
            try store.execute(saveRequest)
        } catch {
            print("Failed to delete contact: \(error)")
        }
    }
    
    // MARK: - Export Contact Card
    
    func exportContactCard(identifier: String) -> Data? {
        guard let contact = getContact(identifier: identifier) else { return nil }
        
        do {
            return try CNContactVCardSerialization.data(with: [contact])
        } catch {
            print("Failed to export vCard: \(error)")
            return nil
        }
    }
}

// MARK: - Directory Entry View Model

struct DirectoryEntry: Identifiable {
    let id = UUID()
    let user: User
    let contactIdentifier: String?
    let thumbnailData: Data?
    let displayName: String
    let subtitle: String
    let sharingLevel: ContactSharingLevel
}

// MARK: - User Directory View

struct UserDirectoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]
    
    @State private var directoryEntries: [DirectoryEntry] = []
    @State private var searchText = ""
    @State private var showingContactPicker = false
    @State private var selectedEntry: DirectoryEntry?
    @State private var hasContactAccess = false
    
    var filteredEntries: [DirectoryEntry] {
        if searchText.isEmpty {
            return directoryEntries
        }
        return directoryEntries.filter { entry in
            entry.displayName.localizedCaseInsensitiveContains(searchText) ||
            entry.user.username.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("NightGard Community Directory")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Text("\(directoryEntries.count) members")
                    .foregroundColor(.secondary)
            }
            .padding()
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search community...", text: $searchText)
            }
            .padding(8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            .padding(.horizontal)
            
            // Directory list
            List {
                ForEach(filteredEntries) { entry in
                    DirectoryEntryRow(entry: entry) {
                        selectedEntry = entry
                    }
                }
            }
            .listStyle(.plain)
        }
        .task {
            await loadDirectory()
        }
        .sheet(item: $selectedEntry) { entry in
            ContactCardSheet(entry: entry)
        }
    }
    
    private func loadDirectory() async {
        // Request contact access
        hasContactAccess = await ContactManager.shared.requestAccess()
        
        // Load directory entries
        var entries: [DirectoryEntry] = []
        
        for user in users {
            // Skip private users (not in directory)
            // For now, assume all users are community shared
            // We'll add sharingLevel to User model later
            
            var thumbnailData: Data?
            // TODO: Add contactID field to User model
            // For now, skip contact lookup
            /*
            if let contactID = user.contactID,
               let contact = ContactManager.shared.getContact(identifier: contactID) {
                thumbnailData = contact.thumbnailImageData
            }
            */
            
            let entry = DirectoryEntry(
                user: user,
                contactIdentifier: nil, // TODO: user.contactID when added
                thumbnailData: thumbnailData,
                displayName: user.realName ?? user.username,
                subtitle: user.username,
                sharingLevel: .communityShared
            )
            entries.append(entry)
        }
        
        directoryEntries = entries.sorted { $0.displayName < $1.displayName }
    }
}

// MARK: - Directory Entry Row

struct DirectoryEntryRow: View {
    let entry: DirectoryEntry
    let onMenuTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            if let imageData = entry.thumbnailData,
               let nsImage = NSImage(data: imageData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Text(String(entry.displayName.prefix(1)))
                            .font(.title2)
                            .foregroundColor(.white)
                    }
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.displayName)
                    .font(.headline)
                Text("@\(entry.user.username)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if let realName = entry.user.realName {
                    Text(realName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Three-dot menu
            Button(action: onMenuTap) {
                Image(systemName: "ellipsis")
                    .font(.title3)
                    .foregroundColor(.primary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Contact Card Sheet

struct ContactCardSheet: View {
    let entry: DirectoryEntry
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingContactUI = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Large thumbnail
                if let imageData = entry.thumbnailData,
                   let nsImage = NSImage(data: imageData) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 120, height: 120)
                        .overlay {
                            Text(String(entry.displayName.prefix(1)))
                                .font(.system(size: 48))
                                .foregroundColor(.white)
                        }
                }
                
                VStack(spacing: 8) {
                    Text(entry.displayName)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("@\(entry.user.username)")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                // Stats
                HStack(spacing: 40) {
                    VStack {
                        Text("\(entry.user.totalCalls)")
                            .font(.headline)
                        Text("Calls")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack {
                        Text("\(entry.user.totalMessages)")
                            .font(.headline)
                        Text("Messages")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack {
                        Text("\(entry.user.securityLevel)")
                            .font(.headline)
                        Text("Level")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                
                Spacer()
                
                // Add to Contacts button
                Button(action: {
                    addToContacts()
                }) {
                    Label("Add to My Contacts", systemImage: "person.badge.plus")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Contact Card")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func addToContacts() {
        guard let contactID = entry.contactIdentifier,
              let contact = ContactManager.shared.getContact(identifier: contactID) else {
            return
        }
        
        // Open iOS Contacts to add/review the contact
        // This uses the system contact picker
        showingContactUI = true
    }
}

#Preview {
    UserDirectoryView()
        .modelContainer(for: [User.self])
}
