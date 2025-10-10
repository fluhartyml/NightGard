//
//  UserSheet.swift
//  NightGard
//
//  User account creation and editing interface
//

import SwiftUI
import SwiftData
import Contacts

struct UserSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var contactsManager = ContactsManager()
    @State private var showingContactPicker = false
    @State private var searchText = ""
    @State private var searchResults: [CNContact] = []
    @State private var isSearching = false
    
    // User properties
    @State private var name: String
    @State private var handle: String
    @State private var password: String
    @State private var securityLevel: Int
    @State private var isActive: Bool
    
    let user: User?
    let onSave: (User) -> Void
    
    init(user: User? = nil, onSave: @escaping (User) -> Void) {
        self.user = user
        self.onSave = onSave
        
        // Initialize state from existing user or defaults
        _name = State(initialValue: user?.name ?? "")
        _handle = State(initialValue: user?.handle ?? "")
        _password = State(initialValue: user?.password ?? "")
        _securityLevel = State(initialValue: user?.securityLevel ?? 10)
        _isActive = State(initialValue: user?.isActive ?? true)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Name Section with Contact Picker
                Section("User Information") {
                    HStack {
                        TextField("Real Name", text: $name)
                        
                        Button {
                            Task {
                                await requestContactsAccess()
                            }
                        } label: {
                            Image(systemName: "person.crop.circle.badge.plus")
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    TextField("Handle", text: $handle)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                
                // Security Section
                Section("Security") {
                    SecureField("Password", text: $password)
                    
                    Picker("Security Level", selection: $securityLevel) {
                        Text("User (10)").tag(10)
                        Text("Moderator (50)").tag(50)
                        Text("Co-Sysop (100)").tag(100)
                        Text("Sysop (255)").tag(255)
                    }
                    
                    Toggle("Account Active", isOn: $isActive)
                }
                
                // Contact Permission Status
                if contactsManager.authorizationStatus == .denied {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Contacts Access Denied")
                                .font(.headline)
                                .foregroundStyle(.red)
                            Text("Enable contacts access in System Settings to import names from your contacts.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(user == nil ? "New User" : "Edit User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveUser()
                    }
                    .disabled(!isValidForm)
                }
            }
            .sheet(isPresented: $showingContactPicker) {
                ContactPickerSheet(
                    contactsManager: contactsManager,
                    searchResults: $searchResults,
                    onSelect: { contact in
                        name = contactsManager.formattedName(for: contact)
                        showingContactPicker = false
                    }
                )
            }
        }
    }
    
    // MARK: - Validation
    
    private var isValidForm: Bool {
        !handle.isEmpty && !password.isEmpty
    }
    
    // MARK: - Actions
    
    private func requestContactsAccess() async {
        switch contactsManager.authorizationStatus {
        case .notDetermined:
            let granted = await contactsManager.requestAccess()
            if granted {
                showingContactPicker = true
            }
            
        case .authorized:
            showingContactPicker = true
            
        case .denied, .restricted:
            // Show alert or guidance to settings
            break
            
        @unknown default:
            break
        }
    }
    
    private func saveUser() {
        if let existingUser = user {
            // Update existing user
            existingUser.name = name
            existingUser.handle = handle
            existingUser.password = password
            existingUser.securityLevel = securityLevel
            existingUser.isActive = isActive
            existingUser.lastModified = Date()
            
            onSave(existingUser)
        } else {
            // Create new user
            let newUser = User(
                name: name,
                handle: handle,
                password: password,
                securityLevel: securityLevel
            )
            newUser.isActive = isActive
            
            modelContext.insert(newUser)
            onSave(newUser)
        }
        
        dismiss()
    }
}

// MARK: - Contact Picker Sheet

struct ContactPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let contactsManager: ContactsManager
    @Binding var searchResults: [CNContact]
    let onSelect: (CNContact) -> Void
    
    @State private var searchText = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading contacts...")
                } else if searchResults.isEmpty && !searchText.isEmpty {
                    ContentUnavailableView(
                        "No Contacts Found",
                        systemImage: "person.crop.circle.badge.questionmark",
                        description: Text("Try a different search term")
                    )
                } else if searchResults.isEmpty {
                    ContentUnavailableView(
                        "No Contacts",
                        systemImage: "person.crop.circle",
                        description: Text("Search for a contact to import their name")
                    )
                } else {
                    List(searchResults, id: \.identifier) { contact in
                        Button {
                            onSelect(contact)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(contactsManager.formattedName(for: contact))
                                    .font(.headline)
                                
                                if let phone = contactsManager.primaryPhone(for: contact) {
                                    Text(phone)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Contact")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search contacts")
            .onChange(of: searchText) { oldValue, newValue in
                Task {
                    await searchContacts()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .task {
                await searchContacts()
            }
        }
    }
    
    private func searchContacts() async {
        isLoading = true
        searchResults = await contactsManager.fetchContacts(matching: searchText)
        isLoading = false
    }
}

#Preview {
    UserSheet(user: nil) { _ in }
        .modelContainer(for: User.self, inMemory: true)
}
