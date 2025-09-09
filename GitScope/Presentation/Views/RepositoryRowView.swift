//
//  RepositoryRowView.swift
//  GitScope
//
//  Created by Dmytro Yarmolchuk on 02.09.2025.
//

import SwiftUI

struct RepositoryRowView: View {
    let repository: Repository
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: repository.private ? "lock.fill" : "lock.open")
                .foregroundColor(repository.private ? .red : .green)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(repository.name)
                    .font(.headline)
                
                if let description = repository.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                Text(repository.htmlUrl)
                    .font(.caption)
                    .foregroundColor(.blue)
            }
            
            Spacer()
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    Group {
        RepositoryRowView(repository: Repository(
            name: "PublicRepo",
            description: "This is a public repository",
            htmlUrl: "https://github.com/octocat/PublicRepo",
            private: false
        ))
        .padding()
        
        RepositoryRowView(repository: Repository(
            name: "PrivateRepo",
            description: nil,
            htmlUrl: "https://github.com/octocat/PrivateRepo",
            private: true
        ))
        .padding()
        
        RepositoryRowView(repository: Repository(
            name: "LongDescriptionRepo",
            description: "This is a very long description that should be truncated after two lines to keep the row compact and readable",
            htmlUrl: "https://github.com/octocat/LongDescriptionRepo",
            private: false
        ))
        .padding()
    }
}
