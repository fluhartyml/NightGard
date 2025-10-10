//
//  ACS.swift
//  NightGard
//
//  Access Control System with numeric levels and alphabetical flags
//

import Foundation

// MARK: - Access Control System

/// Access Control System for NightGard
/// Manages numeric security levels (0-255) and 26 alphabetical flags (A-Z)
struct ACS {
    /// Numeric security level (0-255)
    var securityLevel: Int
    
    /// 26 alphabetical flags (A-Z) stored as a Set for quick lookup
    var flags: Set<Character>
    
    /// Initialize with security level and optional flags
    init(securityLevel: Int, flags: Set<Character> = []) {
        self.securityLevel = min(max(securityLevel, 0), 255) // Clamp 0-255
        self.flags = flags.filter { $0.isLetter && $0.isUppercase }
    }
    
    /// Initialize from string representation (e.g., "100:ABCM")
    init?(from string: String) {
        let parts = string.split(separator: ":")
        guard let levelStr = parts.first,
              let level = Int(levelStr) else {
            return nil
        }
        
        let flagStr = parts.count > 1 ? String(parts[1]) : ""
        let flagSet = Set(flagStr.uppercased().filter { $0.isLetter })
        
        self.init(securityLevel: level, flags: flagSet)
    }
    
    // MARK: - Flag Management
    
    /// Check if a specific flag is set
    func hasFlag(_ flag: Character) -> Bool {
        return flags.contains(flag.uppercased().first ?? " ")
    }
    
    /// Add a flag
    mutating func addFlag(_ flag: Character) {
        if let char = flag.uppercased().first, char.isLetter {
            flags.insert(char)
        }
    }
    
    /// Remove a flag
    mutating func removeFlag(_ flag: Character) {
        if let char = flag.uppercased().first {
            flags.remove(char)
        }
    }
    
    /// Toggle a flag on/off
    mutating func toggleFlag(_ flag: Character) {
        if let char = flag.uppercased().first, char.isLetter {
            if flags.contains(char) {
                flags.remove(char)
            } else {
                flags.insert(char)
            }
        }
    }
    
    // MARK: - Access Checking
    
    /// Check if this ACS meets or exceeds a required ACS
    /// - Parameter required: The required ACS level
    /// - Returns: True if access is granted
    func hasAccess(required: ACS) -> Bool {
        // Must meet security level requirement
        guard securityLevel >= required.securityLevel else {
            return false
        }
        
        // Must have all required flags
        return required.flags.isSubset(of: flags)
    }
    
    /// Check if security level meets minimum requirement
    func meetsLevel(_ minimumLevel: Int) -> Bool {
        return securityLevel >= minimumLevel
    }
    
    /// Check if user has any of the specified flags
    func hasAnyFlag(in requiredFlags: Set<Character>) -> Bool {
        return !flags.intersection(requiredFlags).isEmpty
    }
    
    /// Check if user has all specified flags
    func hasAllFlags(in requiredFlags: Set<Character>) -> Bool {
        return requiredFlags.isSubset(of: flags)
    }
    
    // MARK: - String Representation
    
    /// Convert to string format: "level:FLAGS"
    func toString() -> String {
        let sortedFlags = flags.sorted()
        let flagString = String(sortedFlags)
        return "\(securityLevel):\(flagString)"
    }
    
    /// Human-readable description
    func description() -> String {
        let sortedFlags = flags.sorted()
        let flagString = sortedFlags.isEmpty ? "none" : String(sortedFlags)
        return "Level \(securityLevel), Flags: \(flagString)"
    }
}

// MARK: - Predefined Access Levels

extension ACS {
    /// Common predefined access levels for NightGard
    static let newUser = ACS(securityLevel: 10, flags: [])
    static let verifiedUser = ACS(securityLevel: 25, flags: [])
    static let powerUser = ACS(securityLevel: 100, flags: [])
    static let godUser = ACS(securityLevel: 255, flags: ["G"]) // G = God (local only)
}

// MARK: - Flag Definitions

/// Standard flag meanings for NightGard
/// Sysop can define custom meanings for their system
enum ACSFlag: Character, CaseIterable {
    case A = "A"  // Can upload files
    case B = "B"  // Can download files
    case C = "C"  // Can create messages
    case D = "D"  // Can delete own messages
    case E = "E"  // Can edit own messages
    case F = "F"  // Access to file areas
    case G = "G"  // God mode (local access only)
    case H = "H"  // Can view hidden areas
    case I = "I"  // Can invite users
    case J = "J"  // Reserved
    case K = "K"  // Can kick users
    case L = "L"  // Can view logs
    case M = "M"  // Message moderator
    case N = "N"  // Can post news/bulletins
    case O = "O"  // Reserved
    case P = "P"  // Can post in restricted areas
    case Q = "Q"  // Reserved
    case R = "R"  // Can read all messages
    case S = "S"  // System operator functions
    case T = "T"  // Can use chat/talk
    case U = "U"  // Can manage users
    case V = "V"  // Can validate new users
    case W = "W"  // Can view who's online
    case X = "X"  // Extended access
    case Y = "Y"  // Reserved
    case Z = "Z"  // Reserved
    
    var description: String {
        switch self {
        case .A: return "Upload files"
        case .B: return "Download files"
        case .C: return "Create messages"
        case .D: return "Delete own messages"
        case .E: return "Edit own messages"
        case .F: return "Access file areas"
        case .G: return "God mode (local only)"
        case .H: return "View hidden areas"
        case .I: return "Invite users"
        case .K: return "Kick users"
        case .L: return "View logs"
        case .M: return "Message moderator"
        case .N: return "Post news/bulletins"
        case .P: return "Post in restricted areas"
        case .R: return "Read all messages"
        case .S: return "System operator"
        case .T: return "Use chat/talk"
        case .U: return "Manage users"
        case .V: return "Validate new users"
        case .W: return "View who's online"
        case .X: return "Extended access"
        default: return "Reserved"
        }
    }
}
