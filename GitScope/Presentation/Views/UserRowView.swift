//
//  UserRowView.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 01.09.2025.
//

import SwiftUI
import CasePaths

struct UserRowView: View {
    @ObservedObject var viewModel: UserRowViewModel
    
    var body: some View {
        NavigationLink(
            unwrap: $viewModel.route,
            case: /UserRowViewModel.Route.repositories,
            onNavigate: viewModel.showRepositories(isActive:),
            destination: { $itemViewModel in
                UserRepositoriesView(
                    viewModel: .withAutoLoad(userLogin: viewModel.user.login)
                )
            }
        ) {
            HStack {
                AsyncImage(url: URL(string: viewModel.user.avatarUrl)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 44, height: 44)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())
                    case .failure:
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 44, height: 44)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                
                Text(viewModel.user.login)
                    .font(.headline)
                
                Spacer()
                
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview("UserRow — light") {
    UserRowView(viewModel: UserRowViewModel(user: .mockOctocat))
        .padding()
}

#Preview("UserRow — dark") {
    UserRowView(viewModel: UserRowViewModel(user: .mockOctocat))
        .padding()
        .preferredColorScheme(.dark)
}
