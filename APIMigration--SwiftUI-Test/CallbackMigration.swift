import Foundation
import Combine
import SwiftUI

    // MARK: - Service
final class CallbackUserService {
    private let url = URL(string: "https://dummyjson.com/users")!
    
    func callbackFetchUsers(completion: @escaping (Result<[User], Error>) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                return completion(.failure(error))
            }
            guard
                let data else {
                return completion(.failure(URLError(.badURL)))
            }
            do {
                let decodedData = try JSONDecoder().decode(UsersResponse.self, from: data)
                let result = decodedData.users
                return completion(.success(result))
            } catch {
                return completion(.failure(error))
            }
        }
        .resume()
    }
}

    // MARK: - Service Extension
extension CallbackUserService {
    func callbackFetchUsersAsync() async throws -> [User] {
        try await withCheckedThrowingContinuation { continuation in
            callbackFetchUsers { result in
                switch result {
                    case .success(let users):
                        continuation.resume(returning: users)
                    case .failure(let error):
                        continuation.resume(throwing: error)
                }
            }
        }
    }
}

    // MARK: - ViewModel
final class CallbackMigrationViewModel: ObservableObject {
    
    private let service = CallbackUserService()
    
    @Published private(set) var users: [User] = []
    @Published private(set) var errorMessage: String? = nil
    
    func loadUsers() {
        service.callbackFetchUsers { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                    case .success(let users):
                        self?.users = users
                    case .failure(let error):
                        self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

    // MARK: - ViewModel Extenstion
extension CallbackMigrationViewModel {
    func callBackLoadUsersAsync() async {
        do {
            users = try await service.callbackFetchUsersAsync()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}


    // MARK: - View
struct CallbackMigrationView: View {
    @StateObject private var vm = CallbackMigrationViewModel()
    
    var body: some View {
        NavigationStack {
            List(vm.users) { user in
                UserRow(model: user)
            }
            .navigationTitle("Users")
        }
        // Callback API
//        .onAppear {
//            vm.loadUsers()
//        }
        
        
        // Async API
        .task {
            await vm.callBackLoadUsersAsync()
        }
    }
}


