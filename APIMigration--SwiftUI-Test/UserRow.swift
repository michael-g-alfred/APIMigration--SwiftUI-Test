import SwiftUI

struct UserRow: View {
    
    let model: User
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: model.image)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(model.fullName)
                    .font(.headline)
                
                Text(model.email)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
