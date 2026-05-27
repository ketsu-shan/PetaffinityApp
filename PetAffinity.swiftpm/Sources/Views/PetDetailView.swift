import SwiftUI
import UIKit

struct PetDetailView: View {
    let petId: UUID
    @ObservedObject var store: Store
    var onBack: () -> Void
    
    @State private var showingDeleteAlert = false
    @State private var isEditing = false
    @State private var showingShareSheet = false
    
    private var pet: Pet? {
        store.pets.first(where: { $0.id == petId })
    }
    
    var body: some View {
        Group {
            if let pet {
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        HStack {
                            Button(action: onBack) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(12)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                            Spacer()
                            Text("宠物详情")
                                .font(.system(size: 18, weight: .bold))
                            Spacer()
                            Button(action: { showingShareSheet = true }) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(12)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 12)
                        
                        HeroSection(pet: pet)
                        
                        HealthRecordsSection(pet: pet, store: store)
                        
                        DescriptionSection(pet: pet)

                        PetActivitySection(pet: pet, store: store)
                        
                        // Action Buttons
                        VStack(spacing: 10) {
                            Button(action: { isEditing = true }) {
                                HStack {
                                    Image(systemName: "pencil")
                                    Text("修改信息")
                                }
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(AppTheme.primary)
                                .cornerRadius(16)
                            }
                            
                            Button(action: { showingDeleteAlert = true }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("删除档案")
                                }
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red.opacity(0.05))
                                .cornerRadius(16)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        Spacer(minLength: 40)
                    }
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "pawprint.circle")
                        .font(.system(size: 44))
                        .foregroundColor(AppTheme.primary)
                    Text("宠物档案已删除")
                        .font(.system(size: 18, weight: .bold))
                    Button("返回首页", action: onBack)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(AppTheme.primary)
                        .cornerRadius(20)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
        .sheet(isPresented: $isEditing) {
            if let pet {
                AddPetView(store: store, editingPet: pet)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let pet {
                PetShareCardView(pet: pet)
            }
        }
        .alert("确定删除该宠物档案吗？", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                if let pet {
                    store.deletePet(id: pet.id)
                    onBack()
                }
            }
        } message: {
            Text("档案删除后，该宠物关联的账单、日记和提醒也会一并删除，且无法找回。")
        }
    }
}

struct HeroSection: View {
    let pet: Pet
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                WavyShape()
                    .fill(AppTheme.primaryDim.opacity(0.3))
                    .frame(width: 240, height: 240)
                    .rotationEffect(Angle(degrees: 15))
                
                CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 200)
                    .clipShape(WavyShape())
                    .overlay(WavyShape().stroke(Color.white, lineWidth: 6))
                    .shadow(color: Color.black.opacity(0.1), radius: 30, x: 0, y: 15)
            }
            
            VStack(spacing: 8) {
                Text(pet.name)
                    .font(.system(size: 32, weight: .black))
                
                HStack(spacing: 6) {
                    if !pet.breed.isEmpty {
                        DetailTag(text: pet.breed)
                    }
                    DetailTag(text: pet.gender.rawValue)
                    DetailTag(text: pet.ageString)
                    DetailTag(text: pet.isNeutered ? "已绝育" : "未绝育")
                    DetailTag(text: pet.companionshipDays, color: AppTheme.primaryDim)
                }
            }
        }
    }
}

struct DetailTag: View {
    let text: String
    var color: Color = Color.gray.opacity(0.1)
    
    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(8)
    }
}

struct HealthRecordsSection: View {
    let pet: Pet
    @ObservedObject var store: Store

    private var expenses: [Expense] {
        store.expenses.filter { $0.petId == pet.id && Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .year) }
    }

    private var diaries: [DiaryEntry] {
        store.diaries.filter { $0.petId == pet.id && Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .year) }
    }

    private var totalExpense: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    GeneralInfoCard(icon: "calendar", title: "生日", value: pet.birthday, color: .blue)
                    GeneralInfoCard(icon: "house.fill", title: "到家", value: pet.arrivalDate, color: .green)
                }

                HStack(spacing: 12) {
                    PetMetricCard(
                        icon: "yensign.circle.fill",
                        title: "累计消费",
                        value: String(format: "¥%.0f", totalExpense),
                        color: AppTheme.primary
                    )
                    PetMetricCard(
                        icon: "book.closed.fill",
                        title: "累计记录",
                        value: "\(diaries.count)条",
                        color: .orange
                    )
                }
                
                WeightCard(weight: pet.weight, weightHistory: pet.weightHistory)
            }
        }
        .padding(.horizontal)
    }
}

struct GeneralInfoCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
                .frame(width: 26, height: 26)
                .background(color.opacity(0.10))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                Text(value)
                    .font(.system(size: 12, weight: .heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.01), radius: 10)
    }
}

struct PetMetricCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
                .frame(width: 28, height: 28)
                .background(color.opacity(0.10))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                Text(value)
                    .font(.system(size: 18, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.01), radius: 10)
    }
}

struct WeightCard: View {
    let weight: Double
    let weightHistory: [WeightRecord]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("当前体重")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text(String(format: "%.1f kg", weight))
                        .font(.system(size: 20, weight: .heavy))
                }
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(AppTheme.primary)
                    .font(.system(size: 14))
            }
            
            WeightBarChart(records: weightHistory)
                .frame(height: 70)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 10, x: 0, y: 5)
    }
}

struct WeightBarChart: View {
    let records: [WeightRecord]
    
    private var displayRecords: [WeightRecord] {
        Array(records.suffix(7))
    }
    
    private var maxWeight: Double {
        (displayRecords.map(\.weight).max() ?? 1) * 1.1
    }
    
    var body: some View {
        if displayRecords.isEmpty {
            Text("暂无数据")
                .font(.system(size: 10))
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            GeometryReader { geo in
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(Array(displayRecords.enumerated()), id: \.element.id) { idx, record in
                        let height = CGFloat(record.weight / maxWeight) * geo.size.height
                        VStack(spacing: 4) {
                            Text(String(format: "%.1f", record.weight))
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.gray)
                            
                            RoundedRectangle(cornerRadius: 3)
                                .fill(idx == displayRecords.count - 1 ? AppTheme.primary : AppTheme.primary.opacity(0.4))
                                .frame(width: 30, height: max(height, 5))
                        }
                    }
                    if displayRecords.count < 7 {
                        Spacer()
                    }
                }
            }
        }
    }
}

struct DescriptionSection: View {
    let pet: Pet
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                if !pet.medicalHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("过往病史")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.orange)
                        Text(pet.medicalHistory)
                            .font(.system(size: 13))
                            .foregroundColor(.black.opacity(0.8))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.05))
                    .cornerRadius(16)
                }
                
                if !pet.description.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(pet.description)
                            .font(.system(size: 13))
                            .lineSpacing(4)
                            .foregroundColor(.black.opacity(0.8))
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.04))
                    .cornerRadius(16)
                }
            }
        }
        .padding(.horizontal)
    }
}

struct PetActivitySection: View {
    let pet: Pet
    @ObservedObject var store: Store

    private var todayReminders: [Reminder] {
        store.reminders
            .filter { $0.petId == pet.id && !$0.isCompleted && isReminderDueToday($0) }
            .sorted { $0.date < $1.date }
    }

    private var latestDiary: DiaryEntry? {
        store.diaries
            .filter { $0.petId == pet.id }
            .sorted { $0.date > $1.date }
            .first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !todayReminders.isEmpty {
                TodayRemindersCard(reminders: todayReminders)
            }

            if let latestDiary {
                LatestDiaryCard(entry: latestDiary)
            }
        }
        .padding(.horizontal)
    }

    private func isReminderDueToday(_ reminder: Reminder) -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let reminderStart = calendar.startOfDay(for: reminder.date)
        let todayStart = calendar.startOfDay(for: today)

        switch reminder.frequency {
        case .once:
            return calendar.isDate(reminder.date, inSameDayAs: today)
        case .daily:
            return reminderStart <= todayStart
        case .weekly:
            guard reminderStart <= todayStart else { return false }
            return calendar.component(.weekday, from: reminder.date) == calendar.component(.weekday, from: today)
        case .monthly:
            guard reminderStart <= todayStart else { return false }
            return calendar.component(.day, from: reminder.date) == calendar.component(.day, from: today)
        case .quarterly:
            guard reminderStart <= todayStart else { return false }
            let reminderComponents = calendar.dateComponents([.month, .day], from: reminder.date)
            let todayComponents = calendar.dateComponents([.month, .day], from: today)
            guard reminderComponents.day == todayComponents.day,
                  let reminderMonth = reminderComponents.month,
                  let todayMonth = todayComponents.month else { return false }
            return (todayMonth - reminderMonth) % 3 == 0
        case .yearly:
            guard reminderStart <= todayStart else { return false }
            let reminderComponents = calendar.dateComponents([.month, .day], from: reminder.date)
            let todayComponents = calendar.dateComponents([.month, .day], from: today)
            return reminderComponents.month == todayComponents.month && reminderComponents.day == todayComponents.day
        }
    }
}

struct TodayRemindersCard: View {
    let reminders: [Reminder]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("今日提醒", systemImage: "bell.badge.fill")
                    .font(.system(size: 15, weight: .black))
                Spacer()
                Text("\(reminders.count)项")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.primaryDim.opacity(0.35))
                    .cornerRadius(8)
            }

            VStack(spacing: 10) {
                ForEach(reminders.prefix(3)) { reminder in
                    HStack(spacing: 10) {
                        Image(systemName: reminderIcon(for: reminder.type))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppTheme.primary)
                            .frame(width: 26, height: 26)
                            .background(AppTheme.primaryDim.opacity(0.28))
                            .clipShape(Circle())

                        Text(reminder.title)
                            .font(.system(size: 13, weight: .bold))
                            .lineLimit(1)

                        Spacer()

                        Text(reminder.time)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 10, x: 0, y: 5)
    }

    private func reminderIcon(for type: Reminder.ReminderType) -> String {
        switch type {
        case .food: return "fork.knife"
        case .medical: return "cross.case.fill"
        case .supplies: return "drop.fill"
        case .other: return "checklist"
        }
    }
}

struct LatestDiaryCard: View {
    let entry: DiaryEntry

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: entry.date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("最新日记", systemImage: "book.closed.fill")
                    .font(.system(size: 15, weight: .black))
                Spacer()
                Text(dateText)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.primary)
            }

            Text(entry.content.isEmpty ? "记录了新的陪伴瞬间。" : entry.content)
                .font(.system(size: 13))
                .lineSpacing(4)
                .foregroundColor(.black.opacity(0.82))
                .lineLimit(3)

            if !entry.imageData.isEmpty || !entry.images.isEmpty {
                HStack(spacing: 8) {
                    ForEach(entry.imageData.prefix(3), id: \.self) { data in
                        DiaryThumbnail(data: data)
                    }

                    let remaining = max(0, 3 - entry.imageData.count)
                    if remaining > 0 {
                        ForEach(entry.images.prefix(remaining), id: \.self) { urlString in
                            DiaryThumbnail(urlString: urlString)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 10, x: 0, y: 5)
    }
}

struct DiaryThumbnail: View {
    var data: Data?
    var urlString: String?

    var body: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.08))
            .frame(width: 82, height: 82)
            .overlay {
                if let data, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else if let urlString {
                    AsyncImage(url: URL(string: urlString)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.gray.opacity(0.08)
                    }
                }
            }
            .cornerRadius(12)
            .clipped()
    }
}

// Share Card Related Views

struct PetShareCardView: View {
    let pet: Pet
    @Environment(\.dismiss) var dismiss
    @State private var saveSuccess = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("宠物名片")
                    .font(.system(size: 20, weight: .bold))
                    .padding(.top)
                
                // Card UI
                PetInfoCard(pet: pet)
                    .frame(width: 320, height: 480)
                    .cornerRadius(24)
                    .shadow(radius: 10)
                
                if saveSuccess {
                    Text("已成功保存到相册")
                        .font(.system(size: 14))
                        .foregroundColor(.green)
                        .padding(.vertical, 4)
                }
                
                Button(action: saveToPhotos) {
                    HStack {
                        Image(systemName: "arrow.down.to.line.circle.fill")
                        Text("保存到相册")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(AppTheme.primary)
                    .cornerRadius(30)
                }
                
                Spacer()
            }
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
    
    private func saveToPhotos() {
        let card = PetInfoCard(pet: pet)
            .frame(width: 400, height: 600)
        let renderer = ImageRenderer(content: card)
        renderer.scale = UIScreen.main.scale
        
        if let image = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            saveSuccess = true
        }
    }
}

struct PetInfoCard: View {
    let pet: Pet
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [AppTheme.primaryDim, .white], startPoint: .topLeading, endPoint: .bottomTrailing)
            
            VStack(spacing: 20) {
                CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 150)
                    .overlay(Circle().stroke(Color.white, lineWidth: 4))
                    .shadow(radius: 5)
                
                VStack(spacing: 12) {
                    Text(pet.name)
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(AppTheme.onSurface)
                    
                    if !pet.breed.isEmpty {
                        Text(pet.breed)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 15) {
                        InfoLabel(title: "年龄", value: pet.ageString)
                        InfoLabel(title: "体重", value: String(format: "%.1fkg", pet.weight))
                        InfoLabel(title: "相伴", value: pet.companionshipDays)
                    }
                    .padding(.top, 10)
                }
                
                Divider().padding(.horizontal, 40)
                
                Text(pet.description)
                    .font(.system(size: 14))
                    .foregroundColor(.black.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .lineLimit(3)
                
                Spacer()
                
                HStack {
                    Image(systemName: "pawprint.fill")
                    Text("由 PetAffinity 生成")
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppTheme.primary)
                .padding(.bottom, 20)
            }
            .padding(.top, 40)
        }
    }
}

struct InfoLabel: View {
    let title: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.gray)
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.black)
        }
    }
}

struct WavyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0.1 * width, y: 0.2 * height))
        path.addCurve(to: CGPoint(x: 0.9 * width, y: 0.1 * height),
                      control1: CGPoint(x: 0.4 * width, y: -0.1 * height),
                      control2: CGPoint(x: 0.6 * width, y: 0.1 * height))
        path.addCurve(to: CGPoint(x: width, y: 0.8 * height),
                      control1: CGPoint(x: 1.1 * width, y: 0.4 * height),
                      control2: CGPoint(x: 0.9 * width, y: 0.6 * height))
        path.addCurve(to: CGPoint(x: 0.2 * width, y: height),
                      control1: CGPoint(x: 0.8 * width, y: 1.1 * height),
                      control2: CGPoint(x: 0.5 * width, y: 0.9 * height))
        path.addCurve(to: CGPoint(x: 0.1 * width, y: 0.2 * height),
                      control1: CGPoint(x: -0.1 * width, y: 0.6 * height),
                      control2: CGPoint(x: -0.0 * width, y: 0.4 * height))
        
        return path
    }
}
