import Foundation
import Combine
import SwiftUI

    // MARK: - Service
final class AsyncUserService {
    private let url = URL(string: "https://dummyjson.com/users")!
    
    func fetchUsers() async throws -> [User] {
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(UsersResponse.self, from: data).users
    }
}

    // MARK: - ViewModel
@MainActor
final class AsyncViewModel: ObservableObject {
    
    private let service = AsyncUserService()
    
    @Published private(set) var users: [User] = []
    @Published private(set) var errorMessage: String? = nil
    
    
    func loadUsersAsync() async {
        do {
            let users = try await service.fetchUsers()
            self.users = users
        } catch {
            errorMessage = error.localizedDescription
        }

    }
}

    // MARK: - View
struct AsyncView: View {
    @StateObject private var vm = AsyncViewModel()
    
    var body: some View {
        NavigationStack {
            List(vm.users) { user in
                UserRow(model: user)
            }
            .navigationTitle("Users")
        }
        // Async API
        .task {
            await vm.loadUsersAsync()
        }
    }
}


