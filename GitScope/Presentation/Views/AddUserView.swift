//
//  AddUserView.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import SwiftUI

struct AddUserView: View {
    @ObservedObject var viewModel: AddUserViewModel
    @FocusState private var isTextFieldFocused: Bool
        
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Enter GitHub username", text: $viewModel.login)
                .textFieldStyle(CustomTextFieldStyle(
                    isFocused: isTextFieldFocused,
                    hasError: viewModel.errorMessage != nil,
                    isLoading: viewModel.isLoading
                ))
                .focused($isTextFieldFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
            
            if let error = viewModel.errorMessage {
                ErrorMessageView(message: error)
            }
                        
            Spacer()
        }
        .padding(.top, 32)
        .padding(.horizontal, 16)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            isTextFieldFocused = true
        }
    }
}

// MARK: - Supporting Views

private struct CustomTextFieldStyle: TextFieldStyle {
    let isFocused: Bool
    let hasError: Bool
    let isLoading: Bool
    
    func _body(configuration: TextField<Self._Label>) -> some View {
        HStack {
            configuration
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            
            if isLoading {
                ProgressView()
                    .scaleEffect(0.8)
                    .padding(.trailing, 12)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 2)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
        )
        .frame(height: 44)
        .animation(.easeInOut(duration: 0.2), value: isFocused)
        .animation(.easeInOut(duration: 0.2), value: hasError)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
    
    private var borderColor: Color {
        if hasError {
            return .red
        } else if isFocused {
            return .blue
        } else {
            return Color(.systemGray4)
        }
    }
}

private struct ErrorMessageView: View {
    let message: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
                .font(.caption)
            
            Text(message)
                .foregroundColor(.red)
                .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

private struct AddUserButton: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text("Add User")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: isEnabled ? [.blue, .blue.opacity(0.8)] : [.gray, .gray.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(12)
            .shadow(
                color: isEnabled ? Color.blue.opacity(0.3) : Color.clear,
                radius: 5,
                x: 0,
                y: 4
            )
        }
        .disabled(!isEnabled)
        .scaleEffect(isEnabled ? 1.0 : 0.98)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}

// MARK: - Previews

#Preview("Empty Login") {
    NavigationView {
        AddUserView(viewModel: AddUserViewModel())
    }
}

#Preview("Pre-filled Login") {
    NavigationView {
        AddUserView(viewModel: AddUserViewModel(login: "octocat"))
    }
}

#Preview("Error State") {
    NavigationView {
        AddUserView(viewModel: AddUserViewModel(login: "ab"))
    }
}
