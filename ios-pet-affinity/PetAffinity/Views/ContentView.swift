import SwiftUI

struct ContentView: View {
    @StateObject var store = Store()
    @State private var selectedTab = 0
    @State private var selectedPet: Pet? = nil
    @State private var isAddingPet = false
    @State private var isEditingProfile = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main Content Area
            ZStack {
                switch selectedTab {
                case 0:
                    HomeView(
                        store: store,
                        onAddClick: { isAddingPet = true },
                        onPetSelected: { pet in selectedPet = pet },
                        onProfileTap: { isEditingProfile = true }
                    )
                case 1:
                    LedgerView(store: store)
                case 2:
                    DiaryView(store: store)
                case 3:
                    ReminderView(store: store)
                case 4:
                    StatsView(store: store)
                default:
                    HomeView(
                        store: store,
                        onAddClick: { isAddingPet = true },
                        onPetSelected: { pet in selectedPet = pet },
                        onProfileTap: { isEditingProfile = true }
                    )
                }
            }
            .ignoresSafeArea(edges: .bottom)

            // Custom Tab Bar
            customTabBar

            // Pet Detail Overlay
            if let pet = selectedPet {
                PetDetailView(
                    pet: pet,
                    store: store,
                    onBack: { selectedPet = nil }
                )
                .transition(.move(edge: .trailing))
                .zIndex(2)
            }
        }
        .animation(.spring(), value: selectedTab)
        .animation(.spring(), value: selectedPet != nil)
        // Add Pet Sheet
        .sheet(isPresented: $isAddingPet) {
            PetFormView(store: store, existingPet: nil) {
                isAddingPet = false
            }
        }
        // Edit Profile Sheet
        .sheet(isPresented: $isEditingProfile) {
            ProfileEditView(store: store) {
                isEditingProfile = false
            }
        }
    }

    private var customTabBar: some View {
        HStack {
            TabBarItem(icon: "house", label: "首页", isSelected: selectedTab == 0) { selectedTab = 0 }
            TabBarItem(icon: "wallet.pass", label: "账本", isSelected: selectedTab == 1) { selectedTab = 1 }

            // Centered Add Button
            Button(action: { isAddingPet = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(
                        LinearGradient(
                            colors: [AppTheme.primary, AppTheme.primaryDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .offset(y: -20)

            TabBarItem(icon: "book", label: "日记", isSelected: selectedTab == 2) { selectedTab = 2 }
            TabBarItem(icon: "bell", label: "提醒", isSelected: selectedTab == 3) { selectedTab = 3 }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
        .padding(.top, 16)
        .background(
            Color.white
                .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: -10)
                .ignoresSafeArea()
        )
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: isSelected ? "\(icon).fill" : icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? AppTheme.primary : .gray)
                Text(label)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(isSelected ? AppTheme.primary : .gray)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Profile Edit View

struct ProfileEditView: View {
    @ObservedObject var store: Store
    var onDismiss: () -> Void

    @State private var nickname: String = ""
    @State private var bio: String = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("个人信息")) {
                    HStack {
                        Text("昵称")
                        Spacer()
                        TextField("请输入昵称", text: $nickname)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                    HStack {
                        Text("个性签名")
                        Spacer()
                        TextField("一句话介绍自己", text: $bio)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("编辑个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { onDismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        store.userProfile.nickname = nickname
                        store.userProfile.bio = bio
                        onDismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.primaryDark)
                }
            }
            .onAppear {
                nickname = store.userProfile.nickname
                bio = store.userProfile.bio
            }
        }
    }
}

// Preview Provider
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
