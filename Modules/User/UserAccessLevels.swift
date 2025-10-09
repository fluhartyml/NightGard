//
//  UserAccessLevels.swift
//  NightGard
//
//  Security Levels, Permissions, and Access Control
//

import Foundation
import SwiftData

// MARK: - Security Level Definitions

enum SecurityLevel: Int, CaseIterable {
    case newUser = 10           // Unverified, restricted access
    case verifiedUser = 25      // Verified via email, full user access
    case powerUser = 100        // Extended privileges
    case moderator = 150        // Can moderate content
    case administrator = 250    // Full admin, remote access allowed
    case god = 255              // Total control, LOCAL LOGIN ONLY
    
    var emoji: String {
        switch self {
        case .newUser: return "⏳"
        case .verifiedUser: return "✓"
        case .powerUser: return "⚡"
        case .moderator: return "🛡️"
        case .administrator: return "👑"
        case .god: return "🔒"
        }
    }
    
    var displayName: String {
        switch self {
        case .newUser: return "New User"
        case .verifiedUser: return "Verified User"
        case .powerUser: return "Power User"
        case .moderator: return "Moderator"
        case .administrator: return "Administrator"
        case .god: return "God Mode"
        }
    }
    
    var description: String {
        switch self {
        case .newUser:
            return "Unverified - Can message Sysop, read bulletins. Restricted access until email verified."
        case .verifiedUser:
            return "Full access - Can post messages, upload/download files, access all public areas."
        case .powerUser:
            return "Extended privileges - Additional upload quota, special areas access."
        case .moderator:
            return "Can moderate - Delete posts, move messages, manage users in assigned areas."
        case .administrator:
            return "Full admin - System configuration, user management. Can login remotely."
        case .god:
            return "Total control - Unrestricted access to everything. LOCAL LOGIN ONLY."
        }
    }
    
    var restrictions: String {
        switch self {
        case .newUser:
            return "Cannot: Access message bases, file areas, message other users"
        case .verifiedUser:
            return "Standard user restrictions apply"
        case .powerUser:
            return "Minimal restrictions"
        case .moderator:
            return "Can bypass user restrictions in assigned areas"
        case .administrator:
            return "Can bypass most restrictions"
        case .god:
            return "No restrictions - Can do anything"
        }
    }
    
    var canLoginRemotely: Bool {
        switch self {
        case .god:
            return false  // Local login only
        default:
            return true
        }
    }
}

// MARK: - Permission Flags

enum PermissionFlag: String, CaseIterable, Codable {
    // Upload/Download
    case canUploadFiles = "Can Upload Files"
    case canDownloadFiles = "Can Download Files"
    case unlimitedDownloads = "Unlimited Downloads"
    case exemptFromRatios = "Exempt From Ratios"
    
    // Messaging
    case canPostMessages = "Can Post Messages"
    case canDeleteOwnMessages = "Can Delete Own Messages"
    case canDeleteAnyMessage = "Can Delete Any Message"
    case canEditAnyMessage = "Can Edit Any Message"
    case canSendPrivateMessages = "Can Send Private Messages"
    
    // Content
    case canCreateBulletins = "Can Create Bulletins"
    case canEditBulletins = "Can Edit Bulletins"
    case canAccessHiddenAreas = "Can Access Hidden Areas"
    
    // Moderation
    case canBanUsers = "Can Ban Users"
    case canEditUsers = "Can Edit Users"
    case canDeleteUsers = "Can Delete Users"
    case canViewSysopLogs = "Can View Sysop Logs"
    
    // System
    case canChangeSystemSettings = "Can Change System Settings"
    case canShutdownSystem = "Can Shutdown System"
    case bypassTimeLimit = "Bypass Time Limit"
    case invisibleMode = "Invisible Mode"
    
    var emoji: String {
        switch self {
        case .canUploadFiles: return "⬆️"
        case .canDownloadFiles: return "⬇️"
        case .unlimitedDownloads: return "♾️"
        case .exemptFromRatios: return "🎁"
        case .canPostMessages: return "💬"
        case .canDeleteOwnMessages: return "🗑️"
        case .canDeleteAnyMessage: return "🗑️"
        case .canEditAnyMessage: return "✏️"
        case .canSendPrivateMessages: return "✉️"
        case .canCreateBulletins: return "📢"
        case .canEditBulletins: return "📝"
        case .canAccessHiddenAreas: return "🔓"
        case .canBanUsers: return "🚫"
        case .canEditUsers: return "👤"
        case .canDeleteUsers: return "❌"
        case .canViewSysopLogs: return "📋"
        case .canChangeSystemSettings: return "⚙️"
        case .canShutdownSystem: return "🔌"
        case .bypassTimeLimit: return "⏰"
        case .invisibleMode: return "👻"
        }
    }
}

// MARK: - Default Permissions by Level

struct AccessControl {
    static func defaultPermissions(for level: Int) -> [PermissionFlag] {
        let securityLevel = SecurityLevel(rawValue: level) ?? .newUser
        
        switch securityLevel {
        case .newUser:
            return []  // Very restricted
            
        case .verifiedUser:
            return [
                .canDownloadFiles,
                .canUploadFiles,
                .canPostMessages,
                .canDeleteOwnMessages,
                .canSendPrivateMessages
            ]
            
        case .powerUser:
            return [
                .canDownloadFiles,
                .canUploadFiles,
                .unlimitedDownloads,
                .canPostMessages,
                .canDeleteOwnMessages,
                .canSendPrivateMessages,
                .bypassTimeLimit
            ]
            
        case .moderator:
            return [
                .canDownloadFiles,
                .canUploadFiles,
                .unlimitedDownloads,
                .exemptFromRatios,
                .canPostMessages,
                .canDeleteOwnMessages,
                .canDeleteAnyMessage,
                .canEditAnyMessage,
                .canSendPrivateMessages,
                .canEditBulletins,
                .canBanUsers,
                .canEditUsers,
                .bypassTimeLimit
            ]
            
        case .administrator:
            return [
                .canDownloadFiles,
                .canUploadFiles,
                .unlimitedDownloads,
                .exemptFromRatios,
                .canPostMessages,
                .canDeleteOwnMessages,
                .canDeleteAnyMessage,
                .canEditAnyMessage,
                .canSendPrivateMessages,
                .canCreateBulletins,
                .canEditBulletins,
                .canAccessHiddenAreas,
                .canBanUsers,
                .canEditUsers,
                .canDeleteUsers,
                .canViewSysopLogs,
                .canChangeSystemSettings,
                .bypassTimeLimit,
                .invisibleMode
            ]
            
        case .god:
            return PermissionFlag.allCases  // All permissions
        }
    }
    
    static func canAccess(user: User, permission: PermissionFlag) -> Bool {
        // God level has all permissions
        if user.securityLevel == SecurityLevel.god.rawValue {
            return true
        }
        
        // Check default permissions for level
        let defaultPerms = defaultPermissions(for: user.securityLevel)
        if defaultPerms.contains(permission) {
            return true
        }
        
        // TODO: Check custom permission flags when User model updated
        return false
    }
    
    static func canAccessArea(user: User, minimumLevel: Int) -> Bool {
        return user.securityLevel >= minimumLevel
    }
}

// MARK: - Security Level Display

struct SecurityLevelDisplay {
    static func formatLevel(_ level: Int) -> String {
        if let securityLevel = SecurityLevel(rawValue: level) {
            return "\(securityLevel.emoji) \(level) - \(securityLevel.displayName)"
        }
        return "\(level) - Custom Level"
    }
    
    static func getLevelDescription(_ level: Int) -> String {
        if let securityLevel = SecurityLevel(rawValue: level) {
            return securityLevel.description
        }
        return "Custom security level with specific permissions"
    }
    
    static func getLevelRestrictions(_ level: Int) -> String {
        if let securityLevel = SecurityLevel(rawValue: level) {
            return securityLevel.restrictions
        }
        return "Custom restrictions apply"
    }
}

// MARK: - User Extension for Access Control

extension User {
    func hasPermission(_ permission: PermissionFlag) -> Bool {
        return AccessControl.canAccess(user: self, permission: permission)
    }
    
    func canAccessArea(minimumLevel: Int) -> Bool {
        return AccessControl.canAccessArea(user: self, minimumLevel: minimumLevel)
    }
    
    var isNewUser: Bool {
        return securityLevel == SecurityLevel.newUser.rawValue
    }
    
    var isVerified: Bool {
        return securityLevel >= SecurityLevel.verifiedUser.rawValue
    }
    
    var isModerator: Bool {
        return securityLevel >= SecurityLevel.moderator.rawValue
    }
    
    var isAdministrator: Bool {
        return securityLevel >= SecurityLevel.administrator.rawValue
    }
    
    var isGod: Bool {
        return securityLevel == SecurityLevel.god.rawValue
    }
}
