//
//  UsersListView.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import SwiftUI
import CasePaths

struct UsersListView: View {
    @ObservedObject var viewModel: UsersListViewModel
    
    var body: some View {
        ZStack {
            if viewModel.users.isEmpty {
                EmptyUsersView {
                    viewModel.addButtonTapped()
                }
                .transition(.opacity.combined(with: .scale))
            } else {
                List {
                    ForEach(viewModel.users, content: UserRowView.init(viewModel:))
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.users.isEmpty)
        .toolbar {
            if !viewModel.users.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    AddButton {
                        viewModel.addButtonTapped()
                    }
                }
            }
        }
        .navigationTitle("Users list")
        .sheet(unwrap: $viewModel.route.case(/UsersListViewModel.Route.add)) { $addUserViewModel in
            NavigationView {
                AddUserView(viewModel: addUserViewModel)
                    .navigationTitle("Add User")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                viewModel.cancelButtonTapped()
                            }
                        }
                        ToolbarItem(placement: .primaryAction) {
                            Button(action: {
                                Task {
                                    guard
                                        let user = await addUserViewModel.fetchUser()
                                    else {
                                        return
                                    }
                                    
                                    let errorMessage = withAnimation {
                                         viewModel.add(user: user)
                                    }
                                    if let errorMessage {
                                        addUserViewModel.errorMessage = errorMessage
                                    }
                                }
                            }) {
                                if addUserViewModel.isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Text("Add")
                                }
                            }
                        }
                    }
            }
            .interactiveDismissDisabled(addUserViewModel.isLoading)
        }
    }
}

struct EmptyUsersView: View {
    let onAddUser: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "person.3")
                .font(.system(size: 64, weight: .regular))
                .foregroundColor(.secondary)
                .symbolRenderingMode(.monochrome)
            
            VStack(spacing: 8) {
                Text("No Users Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Add your first GitHub user to explore repositories and profiles.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.horizontal, 32)
            
            Button {
                onAddUser()
            } label: {
                Label("Add User", systemImage: "plus.circle.fill")
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview("Empty State") {
    NavigationView {
        UsersListView(viewModel: .init())
    }
}

#Preview {
    NavigationView {
        UsersListView(viewModel: .init(users: [
            .init(user: .mockOctocat),
            .init(user: .mockApple),
            .init(user: .mockTorvalds)
        ]))
    }
}
