import SwiftUI

struct PetDetailView: View {
    var pet: Pet
    @ObservedObject var store: Store
    var onBack: () -> Void

    @State private var showEditSheet = false
    @State private var showShareCard = false
    @State private var showDeleteConfirm = false

    // Derive live pet from store so edits reflect immediately
    private var livePet: Pet {
        store.pets.first(where: { $0.id == pet.id }) ?? pet
    }

    var body: some View {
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
                    Button(action: { showShareCard = true }) {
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

                // Hero Section
                heroSection

                // Health Records
                healthSection

                // Description
                descriptionSection

                // Action Buttons
                actionButtons
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
        // Edit sheet
        .sheet(isPresented: $showEditSheet) {
            PetFormView(store: store, existingPet: livePet) {
                showEditSheet = false
            }
        }
        // Share card sheet
        .sheet(isPresented: $showShareCard) {
            PetShareCardView(pet: livePet)
        }
        // Delete confirm
        .alert("删除宠物档案", isPresented: $showDeleteConfirm) {
            Button("删除", role: .destructive) {
                store.deletePet(id: livePet.id)
                onBack()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("确定要删除 \(livePet.name) 的档案吗？此操作不可撤销。")
        }
    }

    // MARK: - Sub-sections

    private var heroSection: some View {
        VStack(spacing: 16) {
            ZStack {
                WavyShape()
                    .fill(AppTheme.primaryDim.opacity(0.3))
                    .frame(width: 240, height: 240)
                    .rotationEffect(.degrees(15))

                AsyncImage(url: URL(string: livePet.avatar)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.1)
                }
                .frame(width: 200, height: 200)
                .clipShape(WavyShape())
                .overlay(WavyShape().stroke(Color.white, lineWidth: 6))
                .shadow(color: Color.black.opacity(0.1), radius: 30, x: 0, y: 15)
            }

            VStack(spacing: 4) {
                Text(livePet.name)
                    .font(.system(size: 32, weight: .black))
                HStack(spacing: 8) {
                    // Show breed tag only if breed is filled
                    if !livePet.breed.isEmpty {
                        Text(livePet.breed)
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(AppTheme.primaryDim.opacity(0.4))
                            .cornerRadius(8)
                    }
                    if !livePet.birthday.isEmpty {
                        Text(ageString(from: livePet.birthday))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
        }
    }

    private var healthSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("健康档案")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Text("查看详情报告")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppTheme.primary)
            }

            // Weight Card with real chart
            weightCard

            // Status Grid
            HStack(spacing: 16) {
                StatusCard(icon: "stethoscope", title: "绝育状态",
                           value: livePet.isNeutered ? "已绝育" : "未绝育", color: .purple)
                StatusCard(icon: "medical.thermometer", title: "过往病史",
                           value: livePet.medicalHistory, color: .orange)
            }
        }
        .padding(.horizontal)
    }

    private var weightCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("当前体重")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(livePet.weight, specifier: "%.1f") kg")
                        .font(.system(size: 24, weight: .heavy))
                }
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.white)
                    .padding(10)
                    .background(AppTheme.primary)
                    .cornerRadius(12)
            }

            // Real Weight Trend Bar Chart
            WeightBarChart(records: livePet.weightHistory)
                .frame(height: 90)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: 10)
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("档案描述")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
            Text(livePet.description.isEmpty ? "暂无描述" : livePet.description)
                .font(.system(size: 14, weight: .medium))
                .lineSpacing(6)
                .foregroundColor(Color.black.opacity(0.7))
                .padding(20)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(20)
        }
        .padding(.horizontal)
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { showEditSheet = true }) {
                HStack {
                    Image(systemName: "pencil")
                    Text("修改信息")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AppTheme.primary)
                .cornerRadius(20)
            }

            Button(action: { showDeleteConfirm = true }) {
                Text("删除宠物档案")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.red.opacity(0.05))
                    .cornerRadius(20)
            }
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, 40)
    }

    // MARK: - Helpers

    private func ageString(from birthday: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let birth = f.date(from: birthday) else { return "" }
        let comps = Calendar.current.dateComponents([.year, .month], from: birth, to: Date())
        let y = comps.year ?? 0
        let m = comps.month ?? 0
        if y > 0 { return "\(y)岁\(m)个月" }
        return "\(m)个月"
    }
}

// MARK: - Weight Bar Chart

struct WeightBarChart: View {
    let records: [WeightRecord]

    private var displayRecords: [WeightRecord] {
        // Show last 7 records
        Array(records.suffix(7))
    }

    private var maxWeight: Double {
        (displayRecords.map(\.weight).max() ?? 1) * 1.15
    }
    private var minWeight: Double {
        (displayRecords.map(\.weight).min() ?? 0) * 0.9
    }

    var body: some View {
        if displayRecords.isEmpty {
            Text("暂无体重记录")
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            GeometryReader { geo in
                let barWidth: CGFloat = min((geo.size.width - CGFloat(displayRecords.count - 1) * 6) / CGFloat(displayRecords.count), 36)
                let chartHeight = geo.size.height - 20 // reserve label space

                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(Array(displayRecords.enumerated()), id: \.element.id) { idx, record in
                        let ratio = maxWeight > minWeight
                            ? CGFloat((record.weight - minWeight) / (maxWeight - minWeight))
                            : 0.8
                        let barH = max(chartHeight * ratio, 12)
                        let isLatest = idx == displayRecords.count - 1

                        VStack(spacing: 4) {
                            Text(String(format: "%.1f", record.weight))
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(isLatest ? AppTheme.primaryDark : .gray)
                                .opacity(isLatest ? 1 : 0.6)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    isLatest
                                        ? LinearGradient(colors: [AppTheme.primaryDark, AppTheme.primary],
                                                         startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [AppTheme.primaryDim.opacity(0.6), AppTheme.primaryDim.opacity(0.3)],
                                                         startPoint: .top, endPoint: .bottom)
                                )
                                .frame(width: barWidth, height: barH)

                            Text(shortLabel(for: record))
                                .font(.system(size: 8))
                                .foregroundColor(.gray)
                                .lineLimit(1)
                                .frame(width: barWidth)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
    }

    private func shortLabel(for record: WeightRecord) -> String {
        let f = DateFormatter()
        f.dateFormat = "M/d"
        return f.string(from: record.date)
    }
}

// MARK: - Pet Share Card View

struct PetShareCardView: View {
    let pet: Pet
    @State private var saveSuccess = false
    @State private var saveError: String? = nil
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("分享宠物名片")
                    .font(.system(size: 18, weight: .bold))

                // The card itself
                PetInfoCard(pet: pet)
                    .padding(.horizontal)

                if saveSuccess {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("已保存到相册！")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
                if let err = saveError {
                    Text(err)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button(action: saveCardToPhotos) {
                    HStack {
                        Image(systemName: "square.and.arrow.down")
                        Text("保存到手机相册")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [AppTheme.primaryDark, AppTheme.primary],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(20)
                }
                .padding(.horizontal)

                Button(action: shareCard) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("分享给朋友")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.primaryDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(AppTheme.primaryDim.opacity(0.3))
                    .cornerRadius(20)
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 20)
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func cardImage() -> UIImage {
        let cardView = PetInfoCard(pet: pet)
            .frame(width: 340, height: 480)
        let renderer = ImageRenderer(content: cardView)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage ?? UIImage()
    }

    private func saveCardToPhotos() {
        let image = cardImage()
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        saveSuccess = true
        saveError = nil
    }

    private func shareCard() {
        let image = cardImage()
        let av = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}

// MARK: - Pet Info Card (the visual card)

struct PetInfoCard: View {
    let pet: Pet

    private var ageString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let birth = f.date(from: pet.birthday) else { return "" }
        let comps = Calendar.current.dateComponents([.year, .month], from: birth, to: Date())
        let y = comps.year ?? 0
        let m = comps.month ?? 0
        if y > 0 { return "\(y)岁\(m)个月" }
        return "\(m)个月"
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "E8F5E9"), Color(hex: "C8E6C9"), Color(hex: "A5D6A7")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 180, height: 180)
                .offset(x: 120, y: -80)

            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 120, height: 120)
                .offset(x: -100, y: 100)

            VStack(spacing: 20) {
                // Avatar
                AsyncImage(url: URL(string: pet.avatar)) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    Color.white.opacity(0.3)
                }
                .frame(width: 110, height: 110)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 6)

                // Name + breed
                VStack(spacing: 6) {
                    Text(pet.name)
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(Color(hex: "1B5E20"))

                    HStack(spacing: 8) {
                        if !pet.breed.isEmpty {
                            TagBadge(text: pet.breed, color: Color(hex: "2E7D32"))
                        }
                        TagBadge(text: pet.gender == .male ? "♂ 公" : "♀ 母",
                                 color: pet.gender == .male ? Color.blue : Color.pink)
                        if !ageString.isEmpty {
                            TagBadge(text: ageString, color: Color(hex: "388E3C"))
                        }
                    }
                }

                // Info Grid
                HStack(spacing: 16) {
                    InfoTile(icon: "scalemass", label: "体重", value: "\(pet.weight, specifier: "%.1f") kg")
                    InfoTile(icon: "stethoscope", label: "绝育", value: pet.isNeutered ? "已绝育" : "未绝育")
                    InfoTile(icon: "calendar", label: "入家", value: pet.arrivalDate.replacingOccurrences(of: "-", with: "."))
                }

                // Description snippet
                if !pet.description.isEmpty {
                    Text(pet.description)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "2E7D32").opacity(0.8))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }

                // Footer
                HStack {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 10))
                    Text("PetAffinity · 宠物档案")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(Color(hex: "1B5E20").opacity(0.6))
            }
            .padding(28)
        }
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: 10)
    }
}

struct TagBadge: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(8)
    }
}

struct InfoTile: View {
    let icon: String
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.primaryDark)
            Text(value)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color(hex: "1B5E20"))
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.6))
        .cornerRadius(14)
    }
}

// MARK: - Status Card

struct StatusCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .padding(10)
                .background(color.opacity(0.1))
                .foregroundColor(color)
                .cornerRadius(12)

            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)

            Text(value)
                .font(.system(size: 14, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: 10)
    }
}

// MARK: - WavyShape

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
