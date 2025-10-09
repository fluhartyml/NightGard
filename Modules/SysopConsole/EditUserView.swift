//
//  EditUserView.swift
//  NightGard
//
//  User profile editing interface for Sysop Console
//

import SwiftUI

struct EditUserView: View {
    @State private var username: String = ""
    @State private var realName: String = ""
    @State private var email: String = ""
    @State private var securityLevel: Int = 0
    
    // Matrix green color
    private let matrixGreen = Color(red: 0, green: 1, blue: 0.4)
    
    var body: some View {
        VStack(spacing: 20) {
            Text("[ EDIT USER INFO ]")
                .font(.system(.largeTitle, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(matrixGreen)
            
            Form {
                Section {
                    HStack {
                        Text("Username:")
                            .foregroundColor(matrixGreen)
                            .font(.system(.body, design: .monospaced))
                        TextField("", text: $username)
                            .textFieldStyle(.plain)
                    }
                    
                    HStack {
                        Text("Real Name:")
                            .foregroundColor(matrixGreen)
                            .font(.system(.body, design: .monospaced))
                        TextField("", text: $realName)
                            .textFieldStyle(.plain)
                    }
                    
                    HStack {
                        Text("Email:")
                            .foregroundColor(matrixGreen)
                            .font(.system(.body, design: .monospaced))
                        TextField("", text: $email)
                            .textFieldStyle(.plain)
                    }
                } header: {
                    Text("[ USER DETAILS ]")
                        .foregroundColor(matrixGreen)
                        .font(.system(.headline, design: .monospaced))
                }
                
                Section {
                    Picker("Security Level", selection: $securityLevel) {
                        Text("USER [0]").tag(0)
                        Text("MODERATOR [50]").tag(50)
                        Text("SYSOP [255]").tag(255)
                    }
                    .pickerStyle(.segmented)
                    .font(.system(.body, design: .monospaced))
                } header: {
                    Text("[ SECURITY CLEARANCE ]")
                        .foregroundColor(matrixGreen)
                        .font(.system(.headline, design: .monospaced))
                }
            }
            .formStyle(.grouped)
            .padding()
            .frame(maxWidth: 500)
            
            HStack(spacing: 12) {
                Button("[ CANCEL ]") {
                    // Handle cancel
                }
                .buttonStyle(.bordered)
                .foregroundColor(matrixGreen)
                .font(.system(.body, design: .monospaced))
                
                Button("[ SAVE CHANGES ]") {
                    // Handle save
                }
                .buttonStyle(.borderedProminent)
                .tint(matrixGreen)
                .foregroundColor(.black)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.bold)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EditUserView()
    }
