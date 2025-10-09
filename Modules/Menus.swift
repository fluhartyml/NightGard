//
//  Menus.swift
//  NightGard
//
//  ***NightGard Menu System***
//

import Foundation
import SwiftData

@Model
final class NightGardMenu {
    var menuName: String
    var displayText: String  // Can contain MCI codes
    var ansiFile: String?    // Optional ANSI art file path
    
    // Access control
    var minimumSecurityLevel: Int
    var maximumSecurityLevel: Int
    
    // Menu behavior
    var timeoutSeconds: Int
    var fallbackMenu: String?  // Where to go on timeout
    var isActive: Bool
    
    init(
        menuName: String,
        displayText: String,
        minimumSecurityLevel: Int = 0,
        timeoutSeconds: Int = 300
    ) {
        self.menuName = menuName
        self.displayText = displayText
        self.minimumSecurityLevel = minimumSecurityLevel
        self.maximumSecurityLevel = 255
        self.timeoutSeconds = timeoutSeconds
        self.isActive = true
    }
}

@Model
final class NightGardMenuItem {
    var menu: NightGardMenu
    var hotkey: String  // Single character or command
    var commandDescription: String
    var action: String  // Action to perform
    var minimumSecurityLevel: Int
    
    // Behavior
    var displayOrder: Int
    var isHidden: Bool
    var isActive: Bool
    
    init(
        menu: NightGardMenu,
        hotkey: String,
        commandDescription: String,
        action: String,
        displayOrder: Int,
        minimumSecurityLevel: Int = 0
    ) {
        self.menu = menu
        self.hotkey = hotkey
        self.commandDescription = commandDescription
        self.action = action
        self.displayOrder = displayOrder
        self.minimumSecurityLevel = minimumSecurityLevel
        self.isHidden = false
        self.isActive = true
    }
}
