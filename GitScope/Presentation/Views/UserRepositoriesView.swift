//
//  UserRepositoriesView.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 02.09.2025.
//

import SwiftUI

struct UserRepositoriesView: View {
    @ObservedObject var viewModel: UserRepositoriesViewModel
    
    var body: some View {
        List(viewModel.repositories) { repo in
            RepositoryRowView(repository: repo)
        }
        .navigationTitle("Repositories")
    }
}

#Preview {
    NavigationView {
        UserRepositoriesView(
            viewModel: .withAutoLoad(userLogin: "apple")
        )
    }
}
