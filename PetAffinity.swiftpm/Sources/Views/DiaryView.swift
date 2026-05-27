import SwiftUI
import PhotosUI
import MapKit

struct DiaryView: View {
    @ObservedObject var store: Store
    var onAddPet: () -> Void = {}
    @State private var diaryToDelete: DiaryEntry? = nil
    @State private var showingDeleteAlert = false
    
    @State private var selectedPetFilter: UUID? = nil
    @State private var selectedDiaryForDetail: DiaryEntry? = nil
    @State private var diaryToEdit: DiaryEntry? = nil
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                if store.pets.isEmpty {
                    FirstPetEmptyStateScreen(
                        icon: "book.closed.fill",
                        title: "先添加一只宠物",
                        message: "日记需要关联到宠物档案。创建第一只宠物后，就可以记录照片、地点和陪伴瞬间。",
                        buttonTitle: "去添加宠物",
                        action: onAddPet
                    )
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitleWithFilter(title: "日记", selectedPetFilter: $selectedPetFilter, store: store)
                            .padding(.horizontal)
                            .padding(.top, 46)
                            .padding(.bottom, 26)

                        ScrollView {
                            DiaryTimelineList(
                                store: store,
                                selectedPetFilter: selectedPetFilter,
                                diaryToDelete: $diaryToDelete,
                                showingDeleteAlert: $showingDeleteAlert,
                                selectedDiaryForDetail: $selectedDiaryForDetail
                            )

                            Spacer(minLength: 120)
                        }
                    }
                }
                
                if !store.pets.isEmpty {
                    DiaryFAB(action: {
                        diaryToEdit = DiaryEntry(
                            petId: store.pets.first?.id ?? UUID(),
                            content: "",
                            images: [],
                            location: "",
                            date: Date(),
                            time: ""
                        )
                    })
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .sheet(item: $diaryToEdit) { diary in
                let isNew = !store.diaries.contains(where: { $0.id == diary.id })
                AddDiaryView(store: store, editingDiary: isNew ? nil : diary)
            }
            .navigationDestination(for: DiaryEntry.self) { diary in
                DiaryDetailView(entry: diary, pet: store.pets.first { $0.id == diary.petId }, onModify: {
                    diaryToEdit = diary
                })
            }
            .onChange(of: store.pets) { pets in
                if let selectedPetFilter, !pets.contains(where: { $0.id == selectedPetFilter }) {
                    self.selectedPetFilter = nil
                }
            }
            .alert("确定删除这条日记吗？", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) {
                    diaryToDelete = nil
                }
                Button("删除", role: .destructive) {
                    if let diary = diaryToDelete {
                        store.diaries.removeAll { $0.id == diary.id }
                        diaryToDelete = nil
                    }
                }
            } message: {
                Text("删除后记录将永久消失。")
            }
        }
    }
}

struct PageTitleWithFilter: View {
    let title: String
    @Binding var selectedPetFilter: UUID?
    @ObservedObject var store: Store
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.system(size: 34, weight: .black))
                .foregroundColor(.black)
            
            if !store.pets.isEmpty {
                PetFilterMenu(selectedPetFilter: $selectedPetFilter, store: store)
            }
            
            Spacer()
        }
    }
}

struct PetFilterMenu: View {
    @Binding var selectedPetFilter: UUID?
    @ObservedObject var store: Store
    
    var body: some View {
        Menu {
            Button("全部宠物", action: { selectedPetFilter = nil })
            Divider()
            ForEach(store.pets) { pet in
                Button(pet.name, action: { selectedPetFilter = pet.id })
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundColor(AppTheme.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(AppTheme.primaryDim.opacity(0.28))
            .clipShape(Capsule())
        }
    }
}

struct DiaryTimelineList: View {
    @ObservedObject var store: Store
    let selectedPetFilter: UUID?
    @Binding var diaryToDelete: DiaryEntry?
    @Binding var showingDeleteAlert: Bool
    @Binding var selectedDiaryForDetail: DiaryEntry?
    
    private var groupedDiaries: [(Date, [DiaryEntry])] {
        let calendar = Calendar.current
        let filtered = store.diaries.filter { selectedPetFilter == nil || $0.petId == selectedPetFilter }
        let grouped = Dictionary(grouping: filtered) { diary in
            calendar.date(from: calendar.dateComponents([.year, .month], from: diary.date))!
        }
        return grouped.sorted { $0.key > $1.key }
    }
    
    var body: some View {
        VStack(spacing: 32) {
            ForEach(groupedDiaries, id: \.0) { monthDate, entries in
                VStack(alignment: .leading, spacing: 16) {
                    // Month Header
                    HStack(spacing: 12) {
                        Circle()
                            .fill(isCurrentMonth(monthDate) ? AppTheme.primary : Color.gray.opacity(0.2))
                            .frame(width: 8, height: 8)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        
                        Text(formatMonth(monthDate))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(isCurrentMonth(monthDate) ? .black : .gray)
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    // Month Entries
                    VStack(spacing: 16) {
                        ForEach(entries.sorted(by: { $0.date > $1.date })) { entry in
                            NavigationLink(value: entry) {
                                DiaryTimelineRow(
                                    entry: entry,
                                    store: store,
                                    onDelete: {
                                        diaryToDelete = entry
                                        showingDeleteAlert = true
                                    }
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
            
            if groupedDiaries.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "pencil.and.outline")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.3))
                    Text(selectedPetFilter == nil ? "暂无日记记录" : "当前宠物暂无日记")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 100)
            }
        }
        .padding(.top, 20)
    }
    
    private func formatMonth(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        if calendar.isDate(date, equalTo: now, toGranularity: .month) && calendar.isDate(date, equalTo: now, toGranularity: .year) {
            return "本月"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: date)
    }
    
    private func isCurrentMonth(_ date: Date) -> Bool {
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .month) &&
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .year)
    }
}

struct HeaderAvatar: View {
    let urlString = "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d"
    var body: some View {
        AsyncImage(url: URL(string: urlString)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Color.gray.opacity(0.1)
        }
        .frame(width: 32, height: 32)
        .clipShape(Circle())
    }
}

struct DiaryFAB: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 48, height: 48)
                .background(
                    LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: AppTheme.primary.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 120)
    }
}

struct DiaryTimelineRow: View {
    let entry: DiaryEntry
    @ObservedObject var store: Store
    let onDelete: () -> Void
    
    var body: some View {
        DiaryContentCard(entry: entry, pet: store.pets.first { $0.id == entry.petId }, onDelete: onDelete)
    }
}

struct DiaryContentCard: View {
    let entry: DiaryEntry
    let pet: Pet?
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("# \(pet?.name ?? "未知宠物")")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppTheme.onSurface)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.primaryDim.opacity(0.4))
                    .cornerRadius(6)
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin")
                    Text(entry.location.isEmpty ? "家里" : entry.location)
                }
                .font(.system(size: 10))
                .foregroundColor(.gray)
                
                Spacer()
                
                Text(formatDate(entry.date))
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppTheme.primary)
            }
            
            Text(entry.content)
                .font(.system(size: 14, weight: .medium))
                .lineSpacing(6)
                .foregroundColor(Color.black.opacity(0.8))
            
            if !entry.images.isEmpty || !entry.imageData.isEmpty {
                HStack(spacing: 8) {
                    // Show local images first
                    ForEach(entry.imageData.prefix(3), id: \.self) { data in
                        if let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .cornerRadius(12)
                                .clipped()
                        }
                    }
                    
                    // Show URL images if there's room
                    let remaining = 3 - entry.imageData.count
                    if remaining > 0 {
                        ForEach(entry.images.prefix(remaining), id: \.self) { img in
                            AsyncImage(url: URL(string: img)) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Color.gray.opacity(0.1)
                            }
                            .frame(width: 80, height: 80)
                            .cornerRadius(12)
                            .clipped()
                        }
                    }
                    
                    let totalCount = entry.images.count + entry.imageData.count
                    if totalCount > 3 {
                        ZStack {
                            Color.gray.opacity(0.1)
                                .frame(width: 80, height: 80)
                                .cornerRadius(12)
                            Text("+\(totalCount - 3)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            
            HStack {
                Text(entry.time)
                    .font(.system(size: 10))
                    .foregroundColor(.gray.opacity(0.6))
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 13))
                        .foregroundColor(.gray.opacity(0.3))
                        .padding(8)
                }
            }
            .padding(.top, -8)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 10)
        .padding(.leading, 24)
    }
    
    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "M月d日"
            return formatter.string(from: date)
        }
    }
}

// --- ADD DIARY VIEW ---

struct AddDiaryView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: Store
    var editingDiary: DiaryEntry?
    
    @State private var content: String = ""
    @State private var location: String = ""
    @State private var date = Date()
    @State private var selectedPetId: UUID = UUID()
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var selectedImageData: [Data] = []
    @State private var existingImages: [String] = []
    @State private var existingImageData: [Data] = []
    @State private var showingPhotoLimitAlert = false
    
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 3, matching: .images) {
                                        VStack(spacing: 6) {
                                            Image(systemName: "camera.badge.ellipsis").font(.system(size: 20))
                                            Text("添加图片").font(.system(size: 10, weight: .bold))
                                        }
                                        .frame(width: 100, height: 100)
                                        .foregroundColor(.gray)
                                        .background(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                                                .foregroundColor(.gray.opacity(0.3))
                                        )
                                    }
                                    
                                    ForEach(existingImageData, id: \.self) { data in
                                        ZStack(alignment: .topTrailing) {
                                            if let uiImage = UIImage(data: data) {
                                                Image(uiImage: uiImage)
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 100, height: 100)
                                                    .cornerRadius(20)
                                                    .clipped()
                                            }
                                            
                                            Button(action: { existingImageData.removeAll { $0 == data } }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(Circle().fill(Color.black.opacity(0.3)))
                                            }
                                            .padding(4)
                                        }
                                    }
                                    
                                    ForEach(existingImages, id: \.self) { img in
                                        ZStack(alignment: .topTrailing) {
                                            AsyncImage(url: URL(string: img)) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: { Color.gray.opacity(0.1) }
                                            .frame(width: 100, height: 100)
                                            .cornerRadius(20)
                                            .clipped()
                                            
                                            Button(action: { existingImages.removeAll { $0 == img } }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(Circle().fill(Color.black.opacity(0.3)))
                                            }
                                            .padding(4)
                                        }
                                    }
                                }
                            }
                            .onChange(of: selectedPhotos) { _ in
                                Task {
                                    let availableSlots = max(0, 3 - currentPhotoCount)
                                    if selectedPhotos.count > availableSlots {
                                        showingPhotoLimitAlert = true
                                    }

                                    guard availableSlots > 0 else {
                                        selectedPhotos = []
                                        return
                                    }

                                    for item in selectedPhotos.prefix(availableSlots) {
                                        if let data = try? await item.loadTransferable(type: Data.self) {
                                            existingImageData.append(data)
                                        }
                                    }
                                    selectedPhotos = []
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("记录心情")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.black.opacity(0.7))
                            
                            TextEditor(text: $content)
                                .padding(16)
                                .frame(minHeight: 180)
                                .scrollContentBackground(.hidden)
                                .background(Color.white)
                                .cornerRadius(24)
                                .font(.system(size: 15))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                                )
                        }
                        
                        VStack(spacing: 12) {
                            HStack(alignment: .center) {
                                HStack(spacing: 12) {
                                    Image(systemName: "pawprint.fill")
                                        .foregroundColor(AppTheme.primary)
                                        .frame(width: 20)
                                    Text("关联宠物")
                                        .font(.system(size: 15, weight: .bold))
                                }
                                .frame(width: 110, alignment: .leading)
                                
                                Spacer()
                                
                                Picker("", selection: $selectedPetId) {
                                    ForEach(store.pets) { pet in
                                        Text(pet.name).tag(pet.id)
                                    }
                                }
                                .pickerStyle(.menu)
                                .labelsHidden()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(20)
                            
                            VStack(spacing: 0) {
                                HStack(alignment: .center) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "mappin.and.ellipse")
                                            .foregroundColor(AppTheme.primary)
                                            .frame(width: 20)
                                        Text("记录地点")
                                            .font(.system(size: 15, weight: .bold))
                                    }
                                    .frame(width: 110, alignment: .leading)
                                    
                                    Spacer()
                                    
                                    TextField("输入地点", text: $location)
                                        .font(.system(size: 14))
                                        .multilineTextAlignment(.trailing)
                                    
                                    // 定位按钮
                                    Button(action: { locationManager.requestLocation() }) {
                                        if locationManager.isLocating {
                                            ProgressView()
                                                .frame(width: 28, height: 28)
                                        } else {
                                            Image(systemName: "location.fill")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.white)
                                                .frame(width: 28, height: 28)
                                                .background(AppTheme.primary)
                                                .clipShape(Circle())
                                        }
                                    }
                                    .disabled(locationManager.isLocating)
                                    .padding(.leading, 8)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                
                                // 错误提示
                                if let err = locationManager.errorMessage {
                                    Text(err)
                                        .font(.system(size: 11))
                                        .foregroundColor(.red.opacity(0.7))
                                        .padding(.horizontal, 16)
                                        .padding(.bottom, 10)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .background(Color.white)
                            .cornerRadius(20)
                            // 当定位成功返回地名时，自动填入
                            .onChange(of: locationManager.locationName) { newName in
                                if !newName.isEmpty {
                                    location = newName
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(editingDiary == nil ? "添加日记" : "修改日记")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .alert("最多上传 3 张照片", isPresented: $showingPhotoLimitAlert) {
                Button("知道了", role: .cancel) { }
            } message: {
                Text("每篇日记最多可以添加 3 张照片。")
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundColor(.gray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: saveDiary) {
                        Text(editingDiary == nil ? "发布" : "保存")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(content.isEmpty ? Color.gray.opacity(0.3) : AppTheme.primary)
                    }
                    .disabled(content.isEmpty)
                }
            }
            .onAppear {
                if let diary = editingDiary {
                    content = diary.content
                    location = diary.location
                    selectedPetId = diary.petId
                    existingImages = diary.images
                    existingImageData = diary.imageData
                } else if let firstPet = store.pets.first {
                    selectedPetId = firstPet.id
                }
            }
        }
    }

    private var currentPhotoCount: Int {
        existingImages.count + existingImageData.count
    }
    
    private func saveDiary() {
        let newDiary = DiaryEntry(
            id: editingDiary?.id ?? UUID(),
            petId: selectedPetId,
            content: content,
            images: existingImages,
            imageData: existingImageData,
            location: location,
            date: date,
            time: DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .short)
        )
        if let editing = editingDiary {
            if let index = store.diaries.firstIndex(where: { $0.id == editing.id }) {
                store.diaries[index] = newDiary
            }
        } else {
            store.diaries.insert(newDiary, at: 0)
        }
        dismiss()
    }
}

struct DiaryDetailView: View {
    let entry: DiaryEntry
    let pet: Pet?
    let onModify: () -> Void
    
    @State private var selectedImageUrl: String? = nil
    
    private var gridColumns: [GridItem] {
        let count = entry.images.count + entry.imageData.count
        let columnCount = (count == 2 || count == 4) ? 2 : (count == 1 ? 1 : 3)
        return Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Info
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        if let pet {
                            CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 48)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(pet?.name ?? "未知宠物").font(.system(size: 17, weight: .bold))
                            Text("\(entry.date.formatted(date: .long, time: .omitted)) · \(entry.time)")
                                .font(.system(size: 12)).foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    
                    if !entry.location.isEmpty {
                        Button(action: {
                            openInMaps(query: entry.location)
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "mappin.and.ellipse")
                                Text(entry.location)
                                Image(systemName: "arrow.up.right.circle")
                                    .font(.system(size: 11))
                                    .opacity(0.6)
                            }
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.primary)
                        }
                        .padding(.leading, 60)
                    }
                }
                .padding(.horizontal)
                
                // Content
                VStack(alignment: .leading, spacing: 16) {
                    Text(entry.content)
                        .font(.system(size: 16))
                        .lineSpacing(6)
                        .foregroundColor(.black.opacity(0.85))
                    
                    if !entry.images.isEmpty || !entry.imageData.isEmpty {
                        LazyVGrid(columns: gridColumns, spacing: 8) {
                            ForEach(entry.imageData, id: \.self) { data in
                                Rectangle()
                                    .fill(Color.gray.opacity(0.1))
                                    .aspectRatio(1, contentMode: .fit)
                                    .overlay(
                                        Group {
                                            if let uiImage = UIImage(data: data) {
                                                Image(uiImage: uiImage)
                                                    .resizable()
                                                    .scaledToFill()
                                            }
                                        }
                                    )
                                    .cornerRadius(8)
                                    .clipped()
                            }
                            
                            ForEach(entry.images, id: \.self) { img in
                                Rectangle()
                                    .fill(Color.gray.opacity(0.1))
                                    .aspectRatio(1, contentMode: .fit)
                                    .overlay(
                                        AsyncImage(url: URL(string: img)) { image in
                                            image.resizable().scaledToFill()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                    )
                                    .cornerRadius(8)
                                    .clipped()
                                    .onTapGesture {
                                        selectedImageUrl = img
                                    }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 50)
            }
            .padding(.top)
        }
        .background(Color.white)
        .navigationTitle("日记详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("编辑") {
                    onModify()
                }
                .foregroundColor(AppTheme.primary)
            }
        }
        .fullScreenCover(item: Binding(
            get: { selectedImageUrl.map { ImageIdentifiable(url: $0) } },
            set: { selectedImageUrl = $0?.url }
        )) { item in
            FullScreenImageView(urlString: item.url)
        }
    }
    
    /// 跳转到系统地图 App 搜索指定地名
    private func openInMaps(query: String) {
        // 优先用 MKLocalSearch 查找坐标后打开，失败时降级到 URL Scheme
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        let search = MKLocalSearch(request: request)
        search.start { response, _ in
            if let item = response?.mapItems.first {
                item.openInMaps(launchOptions: [
                    MKLaunchOptionsMapTypeKey: MKMapType.standard.rawValue
                ])
            } else {
                // 降级：直接用 URL Scheme 搜索
                let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                if let url = URL(string: "maps://?q=\(encoded)") {
                    UIApplication.shared.open(url)
                }
            }
        }
    }
}

// Helper for full screen cover item requirement
struct ImageIdentifiable: Identifiable {
    let id = UUID()
    let url: String
}

struct FullScreenImageView: View {
    let urlString: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            AsyncImage(url: URL(string: urlString)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                ProgressView().tint(.white)
            }
            .onTapGesture { dismiss() }
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(Color.black.opacity(0.5)))
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding()
        }
    }
}
