#if DEBUG
import SwiftUI
import UIKit

enum MarketingCapture {
    static var isActive: Bool {
        UserDefaults.standard.bool(forKey: "MarketingCapture")
            || ProcessInfo.processInfo.arguments.contains("-MarketingCapture")
    }

    static var localeCode: String {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-MarketingLocale"),
           arguments.indices.contains(index + 1) {
            return arguments[index + 1]
        }
        return Locale.current.language.languageCode?.identifier ?? "zh-Hans"
    }

    static var requestedStepNames: [String] {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-MarketingSteps"),
              arguments.indices.contains(index + 1) else {
            return []
        }
        return arguments[index + 1]
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    static func outputDirectory() -> URL? {
        guard let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }

        let directory = documents
            .appendingPathComponent("marketing", isDirectory: true)
            .appendingPathComponent(localeCode, isDirectory: true)

        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    @MainActor
    static func snapshotKeyWindow() -> UIImage? {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let window = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first else {
            return nil
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = window.screen.scale
        format.opaque = true

        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
    }

    static func writePNG(_ image: UIImage, name: String) {
        guard let directory = outputDirectory(),
              let data = image.pngData() else {
            return
        }

        try? data.write(to: directory.appendingPathComponent("\(name).png"), options: [.atomic])
    }
}

@MainActor
final class MarketingCaptureCoordinator {
    private let store: Store
    private let setTab: (Int) -> Void

    init(store: Store, setTab: @escaping (Int) -> Void) {
        self.store = store
        self.setTab = setTab
    }

    func run() async {
        store.applyMarketingDemoData()
        try? await Task.sleep(for: .milliseconds(900))

        let allSteps: [(name: String, tab: Int)] = [
            ("01-home", 0),
            ("02-ledger", 1),
            ("03-diary", 2),
            ("04-reminder", 3)
        ]
        let requestedSteps = Set(MarketingCapture.requestedStepNames)
        let steps = requestedSteps.isEmpty ? allSteps : allSteps.filter { requestedSteps.contains($0.name) }

        for step in steps {
            setTab(step.tab)
            try? await Task.sleep(for: .milliseconds(1400))

            if let image = MarketingCapture.snapshotKeyWindow() {
                MarketingCapture.writePNG(image, name: step.name)
            }
        }
    }
}

extension Store {
    @MainActor
    func applyMarketingDemoData() {
        let today = Date()
        let calendar = Calendar.current

        let naicha = Pet(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "奶茶",
            breed: "金毛",
            avatar: "",
            avatarData: Self.marketingAvatarData(colors: [UIColor(red: 0.94, green: 0.68, blue: 0.43, alpha: 1), UIColor(red: 0.53, green: 0.32, blue: 0.20, alpha: 1)], symbol: "pawprint.fill"),
            birthday: "2021-05-12",
            arrivalDate: "2021-07-20",
            gender: .female,
            weight: 24.6,
            isNeutered: true,
            medicalHistory: "年度疫苗已完成，肠胃较敏感。",
            description: "温柔亲人，最喜欢傍晚散步。",
            weightHistory: Self.weightHistory(base: 24.4)
        )

        let mika = Pet(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "米卡",
            breed: "英短",
            avatar: "",
            avatarData: Self.marketingAvatarData(colors: [UIColor(red: 0.70, green: 0.81, blue: 0.78, alpha: 1), UIColor(red: 0.30, green: 0.42, blue: 0.40, alpha: 1)], symbol: "cat.fill"),
            birthday: "2022-08-15",
            arrivalDate: "2022-10-02",
            gender: .male,
            weight: 5.2,
            isNeutered: true,
            medicalHistory: "定期驱虫，牙齿需持续观察。",
            description: "安静黏人，喜欢窗边晒太阳。",
            weightHistory: Self.weightHistory(base: 5.1)
        )

        let tuanzi = Pet(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            name: "团子",
            breed: "布偶",
            avatar: "",
            avatarData: Self.marketingAvatarData(colors: [UIColor(red: 1.00, green: 0.78, blue: 0.48, alpha: 1), UIColor(red: 0.70, green: 0.39, blue: 0.20, alpha: 1)], symbol: "heart.fill"),
            birthday: "2023-03-01",
            arrivalDate: "2023-05-18",
            gender: .female,
            weight: 4.7,
            isNeutered: false,
            medicalHistory: "体检正常，毛发护理频率较高。",
            description: "好奇心旺盛，最爱追小球。",
            weightHistory: Self.weightHistory(base: 4.6)
        )

        pets = [naicha, mika, tuanzi]
        userProfile = UserProfile(
            nickname: "铲屎官小李",
            avatarURL: "",
            avatarData: Self.marketingAvatarData(colors: [UIColor(red: 0.64, green: 0.86, blue: 0.66, alpha: 1), UIColor(red: 0.20, green: 0.55, blue: 0.28, alpha: 1)], symbol: "person.fill")
        )

        expenses = [
            Expense(petId: naicha.id, category: .medical, amount: 680, title: "年度疫苗接种", date: calendar.date(byAdding: .day, value: -1, to: today) ?? today, time: "09:30"),
            Expense(petId: mika.id, category: .food, amount: 328, title: "进口猫粮", date: calendar.date(byAdding: .day, value: -2, to: today) ?? today, time: "18:20"),
            Expense(petId: tuanzi.id, category: .service, amount: 168, title: "宠物洗护", date: calendar.date(byAdding: .day, value: -4, to: today) ?? today, time: "14:10"),
            Expense(petId: naicha.id, category: .supplies, amount: 156.8, title: "牵引绳与玩具", date: calendar.date(byAdding: .day, value: -7, to: today) ?? today, time: "20:05"),
            Expense(petId: mika.id, category: .medical, amount: 240, title: "口腔护理", date: calendar.date(byAdding: .day, value: -10, to: today) ?? today, time: "10:00")
        ]

        diaries = [
            DiaryEntry(
                petId: naicha.id,
                content: "带奶茶完成了年度体检，医生说状态很好。回家路上买了新的磨牙零食，开心地摇了一路尾巴。",
                images: [],
                imageData: [
                    Self.marketingDiaryImageData(title: "体检记录", color: UIColor(red: 0.42, green: 0.69, blue: 0.45, alpha: 1)),
                    Self.marketingDiaryImageData(title: "健康良好", color: UIColor(red: 0.95, green: 0.63, blue: 0.36, alpha: 1))
                ],
                location: "星河宠物医院",
                date: today,
                time: "10:18"
            ),
            DiaryEntry(
                petId: mika.id,
                content: "午后的阳光刚好落在窗边，米卡睡得很香。记录一下这个软乎乎的安静下午。",
                images: [],
                imageData: [
                    Self.marketingDiaryImageData(title: "午后日记", color: UIColor(red: 0.53, green: 0.66, blue: 0.89, alpha: 1)),
                    Self.marketingDiaryImageData(title: "安心小睡", color: UIColor(red: 0.80, green: 0.58, blue: 0.76, alpha: 1))
                ],
                location: "家里",
                date: calendar.date(byAdding: .day, value: -2, to: today) ?? today,
                time: "15:42"
            ),
            DiaryEntry(
                petId: tuanzi.id,
                content: "新买的小球很受欢迎，追着跑了二十分钟，最后趴在地毯上休息。",
                images: [],
                imageData: [
                    Self.marketingDiaryImageData(title: "玩具时间", color: UIColor(red: 0.32, green: 0.72, blue: 0.68, alpha: 1)),
                    Self.marketingDiaryImageData(title: "活力满满", color: UIColor(red: 0.94, green: 0.52, blue: 0.48, alpha: 1))
                ],
                location: "客厅",
                date: calendar.date(byAdding: .day, value: -5, to: today) ?? today,
                time: "19:26"
            )
        ]

        reminders = [
            Reminder(petId: naicha.id, title: "疫苗接种复查", type: .medical, date: today, time: "09:00", isCompleted: false, frequency: .yearly),
            Reminder(petId: mika.id, title: "驱虫处理", type: .medical, date: calendar.date(byAdding: .day, value: 1, to: today) ?? today, time: "18:30", isCompleted: false, frequency: .monthly),
            Reminder(petId: tuanzi.id, title: "体重记录", type: .other, date: calendar.date(byAdding: .day, value: 2, to: today) ?? today, time: "20:00", isCompleted: true, frequency: .weekly),
            Reminder(petId: naicha.id, title: "洗澡护理", type: .supplies, date: calendar.date(byAdding: .day, value: 4, to: today) ?? today, time: "16:00", isCompleted: false, frequency: .monthly)
        ]
    }

    private static func weightHistory(base: Double) -> [WeightRecord] {
        let calendar = Calendar.current
        return (0..<5).compactMap { index in
            guard let date = calendar.date(byAdding: .month, value: -index, to: Date()) else { return nil }
            return WeightRecord(date: date, weight: base + Double(index) * 0.08)
        }
    }

    private static func marketingAvatarData(colors: [UIColor], symbol: String) -> Data? {
        let size = CGSize(width: 512, height: 512)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            let cgColors = colors.map(\.cgColor) as CFArray
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cgColors, locations: [0, 1])!
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )

            let configuration = UIImage.SymbolConfiguration(pointSize: 178, weight: .bold)
            let image = UIImage(systemName: symbol, withConfiguration: configuration)?
                .withTintColor(.white.withAlphaComponent(0.92), renderingMode: .alwaysOriginal)
            image?.draw(in: rect.insetBy(dx: 150, dy: 150))
        }
        return image.pngData()
    }

    private static func marketingDiaryImageData(title: String, color: UIColor) -> Data {
        let size = CGSize(width: 900, height: 620)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))

            UIColor.white.withAlphaComponent(0.18).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 590, y: -120, width: 390, height: 390))
            context.cgContext.fillEllipse(in: CGRect(x: -90, y: 350, width: 320, height: 320))

            let configuration = UIImage.SymbolConfiguration(pointSize: 120, weight: .bold)
            let paw = UIImage(systemName: "pawprint.fill", withConfiguration: configuration)?
                .withTintColor(.white.withAlphaComponent(0.88), renderingMode: .alwaysOriginal)
            paw?.draw(in: CGRect(x: 90, y: 110, width: 150, height: 150))

            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 58, weight: .heavy),
                .foregroundColor: UIColor.white
            ]
            title.draw(at: CGPoint(x: 90, y: 330), withAttributes: attrs)
        }
        return image.pngData() ?? Data()
    }
}
#endif
