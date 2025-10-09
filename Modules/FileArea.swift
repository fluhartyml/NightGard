//
//  FileArea.swift
//  NightGard
//
//  File Download/Upload Area
//

import Foundation
import SwiftData

@Model
final class FileArea {
    var name: String
    var areaDescription: String
    var path: String  // Storage path for files
    
    // Access control
    var minimumSecurityLevel: Int
    var uploadSecurityLevel: Int  // Might be higher than download
    
    // Statistics
    var fileCount: Int
    var totalBytes: Int64
    var totalDownloads: Int
    var totalUploads: Int
    
    // Configuration
    var allowUploads: Bool
    var allowAnonymous: Bool
    var ratioRequired: Bool  // Upload/download ratio enforcement
    
    init(
        name: String,
        areaDescription: String,
        path: String,
        minimumSecurityLevel: Int = 10,
        uploadSecurityLevel: Int = 20
    ) {
        self.name = name
        self.areaDescription = areaDescription
        self.path = path
        self.minimumSecurityLevel = minimumSecurityLevel
        self.uploadSecurityLevel = uploadSecurityLevel
        
        self.fileCount = 0
        self.totalBytes = 0
        self.totalDownloads = 0
        self.totalUploads = 0
        
        self.allowUploads = true
        self.allowAnonymous = false
        self.ratioRequired = false
    }
}
