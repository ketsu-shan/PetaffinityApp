import SwiftUI
import PhotosUI

struct CustomAvatarView: View {
    let urlString: String
    let data: Data?
    var size: CGFloat = 40
    
    var body: some View {
        Group {
            if let data = data, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                AsyncImage(url: URL(string: urlString)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.1)
                }
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundColor(AppTheme.primary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.primaryDim.opacity(0.25))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

struct HomeView: View {
    @ObservedObject var store: Store
    var onAddClick: () -> Void
    var onPetSelected: (Pet) -> Void
    
    @State private var isSidebarOpen = false
    @State private var path = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        header
                        
                        if !store.pets.isEmpty {
                            petStories
                        }
                        
                        if store.pets.isEmpty {
                            FirstPetEmptyState(
                                icon: "pawprint.circle.fill",
                                title: "创建第一只宠物档案",
                                message: "添加宠物后，就可以开始记录生日、体重、日记、账单和提醒。",
                                buttonTitle: "添加我的第一个毛孩子",
                                action: onAddClick
                            )
                            .padding(.horizontal)
                            .padding(.top, 40)
                        } else {
                            // Pet List
                            VStack(spacing: 20) {
                                ForEach(store.pets) { pet in
                                    PetCard(pet: pet)
                                        .onTapGesture {
                                            onPetSelected(pet)
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
                .background(Color(hex: "F8FAF8").ignoresSafeArea())
                
                // Sidebar Overlay
                if isSidebarOpen {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring()) {
                                isSidebarOpen = false
                            }
                        }
                    
                    HStack {
                        ProfileSidebar(store: store, isSidebarOpen: $isSidebarOpen, onSelect: { menu in
                            path.append(menu)
                        })
                        .transition(.move(edge: .leading))
                        Spacer()
                    }
                    .ignoresSafeArea()
                }
            }
            .navigationDestination(for: String.self) { menu in
                switch menu {
                case "个人信息":
                    ProfileSettingsView(store: store)
                case "关于我们":
                    AboutUsView()
                case "隐私政策":
                    PrivacyPolicyView()
                default:
                    PlaceholderDetailView(title: menu)
                }
            }
        }
    }
    
    private var header: some View {
        HStack(spacing: 14) {
            Button(action: openSidebar) {
                CustomAvatarView(urlString: store.userProfile.avatarURL, data: store.userProfile.avatarData, size: 44)
                    .background(Circle().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
            }
            
            Text("宠昵")
                .font(.system(size: 26, weight: .black))
                .foregroundColor(AppTheme.onSurface.opacity(0.88))
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 24)
    }
    
    private func openSidebar() {
        withAnimation(.spring()) {
            isSidebarOpen = true
        }
    }
    
    private var petStories: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 22) {
                ForEach(store.pets) { pet in
                    VStack(spacing: 10) {
                        Button(action: { onPetSelected(pet) }) {
                            CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 58)
                                .overlay(
                                    Circle()
                                        .stroke(AppTheme.primaryDim, lineWidth: 2)
                                        .padding(-6)
                                )
                                .padding(6)
                        }
                        
                        Text(pet.name)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppTheme.onSurface.opacity(0.82))
                            .lineLimit(1)
                    }
                }
                
                VStack(spacing: 10) {
                    Button(action: { onAddClick() }) {
                        Circle()
                            .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [4]))
                            .frame(width: 58, height: 58)
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundColor(.gray)
                            )
                            .padding(6)
                    }
                    Text("添加")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, 14)
    }
}

struct FirstPetEmptyState: View {
    let icon: String
    let title: String
    let message: String
    let buttonTitle: String
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: icon)
                .font(.system(size: 42, weight: .semibold))
                .foregroundColor(AppTheme.primary)
                .frame(width: 88, height: 88)
                .background(AppTheme.primaryDim.opacity(0.28))
                .clipShape(Circle())
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(AppTheme.onSurface)
                
                Text(message)
                    .font(.system(size: 14))
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
            }
            
            Button(action: action) {
                Text(buttonTitle)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(AppTheme.primary)
                    .cornerRadius(24)
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.04), radius: 18, x: 0, y: 8)
    }
}

struct FirstPetEmptyStateScreen: View {
    let icon: String
    let title: String
    let message: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        VStack {
            Spacer()
            FirstPetEmptyState(
                icon: icon,
                title: title,
                message: message,
                buttonTitle: buttonTitle,
                action: action
            )
            .padding(.horizontal)
            Spacer()
        }
        .padding(.bottom, 96)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct ProfileSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: Store
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    
    @State private var nickname: String = ""
    
    var body: some View {
        Form {
            if store.userProfile.nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && store.userProfile.avatarData == nil {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("完善个人信息")
                            .font(.system(size: 17, weight: .bold))
                        Text("设置头像和昵称后，侧边栏会显示你的专属资料。")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 6)
                }
            }
            
            Section("头像") {
                HStack {
                    Spacer()
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        ZStack {
                            if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                CustomAvatarView(urlString: store.userProfile.avatarURL, data: store.userProfile.avatarData, size: 100)
                            }
                        }
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                        .overlay(
                            Image(systemName: "camera.fill")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Circle().fill(Color.black.opacity(0.3)))
                                .offset(x: 35, y: 35)
                        )
                    }
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                selectedImageData = data
                            }
                        }
                    }
                    Spacer()
                }
                .padding(.vertical)
            }
            
            Section("基本信息") {
                HStack {
                    Text("昵称")
                        .font(.system(size: 15, weight: .bold))
                        .frame(width: 100, alignment: .leading)
                    TextField("请输入昵称", text: $nickname)
                        .font(.system(size: 15))
                }
            }
        }
        .navigationTitle("个人信息")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("保存") {
                    saveProfile()
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.primary)
            }
        }
        .onAppear {
            nickname = store.userProfile.nickname
            selectedImageData = store.userProfile.avatarData
        }
    }
    
    private func saveProfile() {
        store.userProfile.nickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        store.userProfile.avatarData = selectedImageData
        dismiss()
    }
}

struct AboutUsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Image(systemName: "paws.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .foregroundColor(.white)
                    .padding(20)
                    .background(AppTheme.primary)
                    .cornerRadius(20)
                    .padding(.top, 40)
                
                VStack(spacing: 12) {
                    Text("PetAffinity")
                        .font(.system(size: 24, weight: .black))
                    Text("Version 1.2.0")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                VStack(alignment: .leading, spacing: 20) {
                    Text("关于应用")
                        .font(.system(size: 18, weight: .bold))
                    
                    Text("PetAffinity 是一款为您记录毛孩子成长点滴、管理日常支出与提醒的温情工具。在这里，每一份陪伴都值得被铭记。")
                        .font(.system(size: 15))
                        .lineSpacing(8)
                        .foregroundColor(.black.opacity(0.7))
                    
                    Text("核心功能")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.top, 10)
                    
                    BulletItem(text: "🐾 日记时光：定格瞬间的美好")
                    BulletItem(text: "💰 智能账本：精细管理每一笔开支")
                    BulletItem(text: "🔔 暖心提醒：不错过任何关爱时刻")
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                Text("Made with Love for Pets")
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.5))
                    .padding(.bottom, 40)
            }
        }
        .navigationTitle("关于我们")
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct BulletItem: View {
    let text: String
    var body: some View {
        HStack(alignment: .top) {
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
    }
}

struct PlaceholderDetailView: View {
    let title: String
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: iconFor(title))
                .font(.system(size: 60))
                .foregroundColor(AppTheme.primary)
            Text(title)
                .font(.system(size: 24, weight: .bold))
            Text("正在精心筹备中...")
                .foregroundColor(.gray)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func iconFor(_ title: String) -> String {
        switch title {
        case "个人信息": return "person.fill"
        case "意见反馈": return "text.bubble.fill"
        case "关于我们": return "info.circle.fill"
        case "隐私政策": return "lock.shield.fill"
        default: return "star.fill"
        }
    }
}

struct PetCard: View {
    let pet: Pet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 68)
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(pet.name)
                                .font(.system(size: 19, weight: .black))
                                .foregroundColor(.black)
                                .lineLimit(1)
                            
                            Text(pet.breed.isEmpty ? pet.gender.rawValue : pet.breed)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.gray.opacity(0.78))
                                .lineLimit(1)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(pet.companionshipDays)
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(AppTheme.primary)
                            Text("陪伴时长")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray.opacity(0.6))
                        }
                    }
                    
                    HStack(spacing: 4) {
                        Text(pet.birthday.replacingOccurrences(of: "-", with: "."))
                        Text("•").foregroundColor(.gray.opacity(0.3))
                        Text("\(pet.weight, specifier: "%.1f")kg")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.gray.opacity(0.8))
                }
            }
            
            Divider()
                .background(Color.gray.opacity(0.1))
            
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
                    .lineLimit(1)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.gray.opacity(0.3))
            }
            .padding(.vertical, 2)
        }
        .padding(18)
        .background(Color.white)
        .cornerRadius(30)
        .shadow(color: Color.black.opacity(0.035), radius: 20, x: 0, y: 10)
    }
}

struct ProfileSidebar: View {
    @ObservedObject var store: Store
    @Binding var isSidebarOpen: Bool
    var onSelect: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            // Profile Header
            VStack(alignment: .leading, spacing: 16) {
                CustomAvatarView(urlString: store.userProfile.avatarURL, data: store.userProfile.avatarData, size: 72)
                    .background(Circle().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.05), radius: 10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(displayName)
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(hasProfile ? .black : .gray)
                    Text("与 \(store.pets.count) 位毛孩子相伴中")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                
                if !hasProfile {
                    Button(action: { navigateTo("个人信息") }) {
                        HStack(spacing: 6) {
                            Image(systemName: "person.crop.circle.badge.plus")
                            Text("创建个人信息")
                        }
                        .foregroundColor(AppTheme.primary)
                        .font(.system(size: 13, weight: .medium))
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.top, 60)
            
            // Menu Items
            VStack(alignment: .leading, spacing: 8) {
                SidebarItem(icon: "person.fill", title: "个人信息") { navigateTo("个人信息") }
                SidebarItem(icon: "text.bubble.fill", title: "意见反馈") { navigateTo("意见反馈") }
                SidebarItem(icon: "lock.shield.fill", title: "隐私政策") { navigateTo("隐私政策") }
                SidebarItem(icon: "info.circle.fill", title: "关于我们") { navigateTo("关于我们") }
            }
            
            Spacer()
            
            // Bottom Section
            HStack {
                Text("Version 1.2.0")
                    .font(.system(size: 11))
                    .foregroundColor(.gray.opacity(0.5))
                Spacer()
                Button("退出登录") {
                    // Logic
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.red.opacity(0.6))
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
        .frame(width: 280)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.1), radius: 20)
    }
    
    private var hasProfile: Bool {
        !store.userProfile.nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || store.userProfile.avatarData != nil
            || !store.userProfile.avatarURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var displayName: String {
        let nickname = store.userProfile.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return nickname.isEmpty ? "还没有个人信息" : nickname
    }
    
    private func navigateTo(_ menu: String) {
        withAnimation { isSidebarOpen = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onSelect(menu)
        }
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 34))
                        .foregroundColor(AppTheme.primary)
                    
                    Text("隐私政策")
                        .font(.system(size: 26, weight: .black))
                    
                    Text("生效日期：2026-05-20")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                .padding(.top, 24)
                
                PrivacySection(
                    title: "数据存储",
                    text: "当前版本不需要登录。你创建的宠物档案、日记、账单、提醒和选择的图片会保存在本机 App 沙盒中，不会上传到 PetAffinity 服务器。"
                )
                
                PrivacySection(
                    title: "照片使用",
                    text: "当你选择宠物头像或日记图片时，App 会将图片用于对应的档案和记录展示。保存宠物信息卡片到相册时，App 会请求写入相册权限。"
                )
                
                PrivacySection(
                    title: "位置使用",
                    text: "当你在日记中主动点击定位时，App 会请求当前位置，用于记录这条日记的位置。你也可以手动填写或修改位置。"
                )
                
                PrivacySection(
                    title: "追踪与分析",
                    text: "当前版本不包含第三方广告、第三方分析或跨 App 追踪。"
                )
                
                PrivacySection(
                    title: "联系我们",
                    text: "如有隐私或支持问题，请联系 moonintahiti@163.com。"
                )
            }
            .padding(24)
        }
        .navigationTitle("隐私政策")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct PrivacySection: View {
    let title: String
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.black.opacity(0.85))
            
            Text(text)
                .font(.system(size: 15))
                .lineSpacing(6)
                .foregroundColor(.black.opacity(0.68))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(18)
    }
}

struct SidebarItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.primary)
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray.opacity(0.2))
            }
            .padding(.vertical, 14)
        }
    }
}
