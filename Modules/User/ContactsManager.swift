//
//  ContactsManager.swift
//  NightGard
//
//  Manages system contacts access and provides contact data
//

import SwiftUI
import Contacts

@Observable
class ContactsManager {
    var authorizationStatus: CNAuthorizationStatus = .notDetermined
    var errorMessage: String?
    
    private let store = CNContactStore()
    
    init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    
    func checkAuthorizationStatus() {
        authorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
    }
    
    func requestAccess() async -> Bool {
        do {
            let granted = try await store.requestAccess(for: .contacts)
            await MainActor.run {
                self.authorizationStatus = granted ? .authorized : .denied
            }
            return granted
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.authorizationStatus = .denied
            }
            return false
        }
    }
    
    // MARK: - Contact Fetching
    
    func fetchContacts(matching searchText: String) async -> [CNContact] {
        guard authorizationStatus == .authorized else {
            return []
        }
        
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor
        ]
        
        var contacts: [CNContact] = []
        
        do {
            if searchText.isEmpty {
                // Fetch all contacts
                let request = CNContactFetchRequest(keysToFetch: keysToFetch)
                try store.enumerateContacts(with: request) { contact, _ in
                    contacts.append(contact)
                }
            } else {
                // Search for matching contacts
                let predicate = CNContact.predicateForContacts(matchingName: searchText)
                contacts = try store.unifiedContacts(matching: predicate, keysToFetch: keysToFetch)
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to fetch contacts: \(error.localizedDescription)"
            }
        }
        
        return contacts.sorted { ($0.givenName + $0.familyName) < ($1.givenName + $1.familyName) }
    }
    
    // MARK: - Contact Formatting
    
    func formattedName(for contact: CNContact) -> String {
        let firstName = contact.givenName
        let lastName = contact.familyName
        
        if !firstName.isEmpty && !lastName.isEmpty {
            return "\(firstName) \(lastName)"
        } else if !firstName.isEmpty {
            return firstName
        } else if !lastName.isEmpty {
            return lastName
        } else {
            return "Unnamed Contact"
        }
    }
    
    func primaryPhone(for contact: CNContact) -> String? {
        guard let phoneNumber = contact.phoneNumbers.first else {
            return nil
        }
        return phoneNumber.value.stringValue
    }
    
    func primaryEmail(for contact: CNContact) -> String? {
        guard let email = contact.emailAddresses.first else {
            return nil
        }
        return email.value as String
    }
}
