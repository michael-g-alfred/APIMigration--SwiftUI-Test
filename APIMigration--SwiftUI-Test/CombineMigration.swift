import Foundation
import Combine
import SwiftUI

    // MARK: - Service
final class CombineUserService {
    private let url = URL(string: "https://dummyjson.com/users")!
    
    func combineFetchUsers() -> AnyPublisher<[User], Error> {
        URLSession.shared.dataTaskPublisher(for: url)
            .map {$0.data}
            .decode(type: UsersResponse.self, decoder: JSONDecoder())
            .map {$0.users}
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

    // MARK: - ViewModel
final class CombineMigrationViewModel: ObservableObject {
    
    private let service = CombineUserService()
    
    @Published private(set) var users: [User] = []
    @Published private(set) var errorMessage: String? = nil
    
    private var cancellable = Set<AnyCancellable>()
    
    func loadUsers() {
        service.combineFetchUsers()
            .sink { completion in
                if case let .failure(error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] users in
                self?.users = users
            }
            .store(in: &cancellable)

    }
}

    // MARK: - ViewModel Extenstion
extension CombineMigrationViewModel {
    func combineLoadUsersAsync() async {
        do {
            for try await users in service.combineFetchUsers().values {
                self.users = users
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}


    // MARK: - View
struct CombineMigrationView: View {
    @StateObject private var vm = CombineMigrationViewModel()
    
    var body: some View {
        NavigationStack {
            List(vm.users) { user in
                UserRow(model: user)
            }
            .navigationTitle("Users")
        }
//         Combine API
//        .onAppear {
//            vm.loadUsers()
//        }
        
        
        // Async API
        .task {
            await vm.combineLoadUsersAsync()
        }
    }
}

