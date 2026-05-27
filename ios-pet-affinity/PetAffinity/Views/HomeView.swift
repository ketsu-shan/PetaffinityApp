import SwiftUI

struct HomeView: View {
    @ObservedObject var store: Store
    var onAddClick: () -> Void
    var onPetSelected: (Pet) -> Void
    var onProfileTap: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                petStories
                VStack(spacing: 20) {
                    ForEach(store.pets) { pet in
                        PetCard(pet: pet)
                            .onTapGesture { onPetSelected(pet) }
                    }
                }
                .padding(.horizontal)
                Spacer(minLength: 120)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button(action: onProfileTap) {
                Image(systemName: store.userProfile.avatarSystemIcon)
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundColor(AppTheme.primaryDark)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("你好，\(store.userProfile.nickname) 👋")
                    .font(.system(size: 16, weight: .bold))
                Text("今天也要好好爱护毛孩子～")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            Spacer()
            HStack(spacing: 16) {
                Image(systemName: "magnifyingglass")
                Image(systemName: "bell")
            }
            .font(.system(size: 20, weight: .medium))
            .foregroundColor(.black)
        }
        .padding(.horizontal)
        .padding(.top, 12)
    }

    private var petStories: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(store.pets) { pet in
                    VStack(spacing: 8) {
                        AsyncImage(url: URL(string: pet.avatar)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color.gray.opacity(0.1)
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppTheme.primary, lineWidth: 2))

                        Text(pet.name)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppTheme.onSurface)
                            .lineLimit(1)
                    }
                    .onTapGesture { onPetSelected(pet) }
                }

                VStack(spacing: 8) {
                    Button(action: onAddClick) {
                        Circle()
                            .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [4]))
                            .frame(width: 60, height: 60)
                            .overlay(Image(systemName: "plus").foregroundColor(.gray))
                    }
                    Text("添加")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal)
        }
    }
}

struct PetCard: View {
    let pet: Pet

    private var companionshipDays: Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let start = formatter.date(from: pet.arrivalDate) {
            let diff = Calendar.current.dateComponents([.day], from: start, to: Date())
            return diff.day ?? 0
        }
        return 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                AsyncImage(url: URL(string: pet.avatar)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.1)
                }
                .frame(width: 80, height: 80)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        HStack(spacing: 6) {
                            Text(pet.name)
                                .font(.system(size: 22, weight: .black))
                            Image(systemName: pet.gender == .male ? "male" : "female")
                                .foregroundColor(pet.gender == .male ? .blue : .pink)
                                .font(.system(size: 14, weight: .bold))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(companionshipDays)")
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(AppTheme.primary)
                            Text("陪伴天数")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.gray.opacity(0.6))
                        }
                    }

                    HStack(spacing: 8) {
                        if !pet.breed.isEmpty {
                            Text(pet.breed)
                        }
                        if !pet.breed.isEmpty {
                            Text("•")
                        }
                        Text(pet.birthday.replacingOccurrences(of: "-", with: "."))
                        Text("•")
                        Text("\(pet.weight, specifier: "%.1f")kg")
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.gray.opacity(0.8))
                }
            }

            Divider()
                .background(Color.gray.opacity(0.1))

            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.primary)
                    Text("今日提醒：")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black.opacity(0.7))
                    Text("年度联苗接种、驱虫")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.gray.opacity(0.3))
            }
            .padding(.vertical, 4)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(32)
        .shadow(color: Color.black.opacity(0.04), radius: 24, x: 0, y: 12)
    }
}
