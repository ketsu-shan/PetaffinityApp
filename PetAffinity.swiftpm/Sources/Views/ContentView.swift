import SwiftUI

struct ContentView: View {
    @StateObject var store = Store()
    @State private var selectedTab = 0 // 0: Home, 1: Ledger, 2: Diary, 3: Reminder, 4: Stats
    @State private var selectedPetId: UUID? = nil
    @State private var isAddingPet = false
    #if DEBUG
    @State private var hasRunMarketingCapture = false
    #endif
    
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main Content Area
            ZStack {
                switch selectedTab {
                case 0:
                    HomeView(store: store, onAddClick: {
                        isAddingPet = true
                    }, onPetSelected: { pet in
                        selectedPetId = pet.id
                    })
                case 1:
                    LedgerView(store: store, onAddPet: {
                        selectedTab = 0
                        isAddingPet = true
                    })
                case 2:
                    DiaryView(store: store, onAddPet: {
                        selectedTab = 0
                        isAddingPet = true
                    })
                case 3:
                    ReminderView(store: store, onAddPet: {
                        selectedTab = 0
                        isAddingPet = true
                    })
                case 4:
                    StatsView(store: store)
                default:
                    HomeView(store: store, onAddClick: {
                        isAddingPet = true
                    }, onPetSelected: { pet in
                        selectedPetId = pet.id
                    })
                }
            }
            .ignoresSafeArea(edges: .bottom)
            
            // Custom Tab Bar
            customTabBar
            
            // Detail Screen Overlay
            if let petId = selectedPetId {
                PetDetailView(petId: petId, store: store) {
                    selectedPetId = nil
                }
                .transition(.move(edge: .trailing))
                .zIndex(2)
            }
        }
        .animation(.spring(), value: selectedTab)
        .animation(.spring(), value: selectedPetId != nil)
        .sheet(isPresented: $isAddingPet) {
            AddPetView(store: store)
        }
        .fullScreenCover(isPresented: .init(get: { shouldShowOnboarding }, set: { _ in })) {
            OnboardingView(onComplete: {
                hasCompletedOnboarding = true
                isAddingPet = true
            }, onSkip: {
                hasCompletedOnboarding = true
            })
        }
        #if DEBUG
        .task {
            guard MarketingCapture.isActive, !hasRunMarketingCapture else { return }
            hasRunMarketingCapture = true
            hasCompletedOnboarding = true
            await MarketingCaptureCoordinator(store: store) { tab in
                selectedPetId = nil
                isAddingPet = false
                selectedTab = tab
            }.run()
        }
        #endif
        .onChange(of: store.pets) { pets in
            if let selectedPetId, !pets.contains(where: { $0.id == selectedPetId }) {
                self.selectedPetId = nil
            }
        }
    }

    private var shouldShowOnboarding: Bool {
        #if DEBUG
        if MarketingCapture.isActive {
            return false
        }
        #endif
        return !hasCompletedOnboarding && store.pets.isEmpty
    }
    
    private var customTabBar: some View {
        HStack {
            TabBarItem(icon: "house", label: "首页", isSelected: selectedTab == 0) { selectedTab = 0 }
            TabBarItem(icon: "wallet.pass", label: "账本", isSelected: selectedTab == 1) { selectedTab = 1 }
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

// Preview Provider
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

// MARK: - Onboarding View

struct OnboardingView: View {
    var onComplete: () -> Void
    var onSkip: () -> Void
    
    var body: some View {
        ZStack {
            Color(hex: "F8FAF8").ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Mascot or Illustration
                ZStack {
                    Circle()
                        .fill(AppTheme.primaryDim.opacity(0.3))
                        .frame(width: 280, height: 280)
                    
                    Image(systemName: "pawprint.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(AppTheme.primary)
                        .rotationEffect(.degrees(-15))
                    
                    Image(systemName: "heart.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.pink.opacity(0.6))
                        .offset(x: 60, y: -60)
                }
                
                VStack(spacing: 16) {
                    Text("欢迎来到 PetAffinity")
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(AppTheme.onSurface)
                    
                    Text("记录毛孩子的成长点滴\n开启一段温馨的陪伴之旅")
                        .font(.system(size: 16))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .lineSpacing(8)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                Button(action: onComplete) {
                    HStack {
                        Text("添加我的第一个毛孩子")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 18)
                    .background(AppTheme.primary)
                    .cornerRadius(30)
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                
                Button(action: onSkip) {
                    Text("先随便看看")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 40)
            }
        }
    }
}
