import Foundation
import SwiftUI

// --- Models ---

struct WeightRecord: Identifiable, Hashable {
    let id: UUID = UUID()
    let date: Date
    let weight: Double
    var label: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        return f.string(from: date)
    }
}

struct Pet: Identifiable, Hashable {
    let id: UUID
    var name: String
    var breed: String
    var avatar: String
    var birthday: String
    var arrivalDate: String
    var gender: Gender
    var weight: Double
    var isNeutered: Bool
    var medicalHistory: String
    var description: String
    var weightHistory: [WeightRecord]

    init(id: UUID = UUID(),
         name: String,
         breed: String,
         avatar: String,
         birthday: String,
         arrivalDate: String,
         gender: Gender,
         weight: Double,
         isNeutered: Bool,
         medicalHistory: String,
         description: String,
         weightHistory: [WeightRecord] = []) {
        self.id = id
        self.name = name
        self.breed = breed
        self.avatar = avatar
        self.birthday = birthday
        self.arrivalDate = arrivalDate
        self.gender = gender
        self.weight = weight
        self.isNeutered = isNeutered
        self.medicalHistory = medicalHistory
        self.description = description
        self.weightHistory = weightHistory
    }

    enum Gender: String, Codable, CaseIterable {
        case male = "公"
        case female = "母"
    }
}

struct Expense: Identifiable {
    let id: UUID = UUID()
    let petId: UUID
    let category: ExpenseCategory
    let amount: Double
    let title: String
    let date: Date
    let time: String
    
    enum ExpenseCategory: String, CaseIterable {
        case food = "食物"
        case medical = "医疗"
        case supplies = "用品"
        case service = "服务"
        case other = "其他"
        
        var icon: String {
            switch self {
            case .food: return "fork.knife"
            case .medical: return "stethoscope"
            case .supplies: return "bag"
            case .service: return "sparkles"
            case .other: return "ellipsis"
            }
        }
    }
}

struct DiaryEntry: Identifiable {
    let id: UUID = UUID()
    let petId: UUID
    let content: String
    let images: [String]
    let location: String
    let date: Date
    let time: String
}

struct Reminder: Identifiable {
    let id: UUID = UUID()
    let petId: UUID
    let title: String
    let type: ReminderType
    let date: Date
    let time: String
    var isCompleted: Bool
    let priority: Priority
    
    enum ReminderType: String, CaseIterable {
        case vaccine = "疫苗"
        case deworm = "驱虫"
        case bath = "洗澡"
        case birthday = "生日"
        case other = "其他"
    }
    
    enum Priority: String {
        case low, medium, high
    }
}

struct UserProfile: Identifiable {
    var id: UUID = UUID()
    var nickname: String
    var bio: String
    var avatarSystemIcon: String
}

// --- Mock Data ---

class Store: ObservableObject {
    @Published var pets: [Pet]
    @Published var expenses: [Expense]
    @Published var diaries: [DiaryEntry]
    @Published var reminders: [Reminder]
    @Published var userProfile: UserProfile
    
    init() {
        let pet1Id = UUID()
        let pet2Id = UUID()
        let pet3Id = UUID()

        let calendar = Calendar.current
        let today = Date()

        func daysAgo(_ n: Int) -> Date {
            calendar.date(byAdding: .day, value: -n, to: today)!
        }

        let puddinHistory: [WeightRecord] = [
            WeightRecord(date: daysAgo(180), weight: 24.0),
            WeightRecord(date: daysAgo(150), weight: 25.2),
            WeightRecord(date: daysAgo(120), weight: 26.8),
            WeightRecord(date: daysAgo(90),  weight: 27.1),
            WeightRecord(date: daysAgo(60),  weight: 27.9),
            WeightRecord(date: daysAgo(30),  weight: 28.0),
            WeightRecord(date: today,          weight: 28.5),
        ]
        let mikaHistory: [WeightRecord] = [
            WeightRecord(date: daysAgo(120), weight: 3.8),
            WeightRecord(date: daysAgo(90),  weight: 3.9),
            WeightRecord(date: daysAgo(60),  weight: 4.0),
            WeightRecord(date: daysAgo(30),  weight: 4.1),
            WeightRecord(date: today,          weight: 4.2),
        ]
        let snowballHistory: [WeightRecord] = [
            WeightRecord(date: daysAgo(90),  weight: 2.8),
            WeightRecord(date: daysAgo(60),  weight: 2.9),
            WeightRecord(date: daysAgo(30),  weight: 3.0),
            WeightRecord(date: today,          weight: 3.1),
        ]

        self.pets = [
            Pet(id: pet1Id, name: "布丁 (Pudding)", breed: "金毛寻回犬",
                avatar: "https://images.unsplash.com/photo-1552053831-71594a27632d",
                birthday: "2021-05-12", arrivalDate: "2021-07-15",
                gender: .male, weight: 28.5, isNeutered: true,
                medicalHistory: "无重大病史",
                description: "布丁体质良好，每年按时接种联苗。曾于 2023 年 5 月因轻微皮肤过敏就医，现已痊愈。日常饮食以高蛋白粮为主，食欲旺盛，精神状态极佳。",
                weightHistory: puddinHistory),
            Pet(id: pet2Id, name: "米卡", breed: "英短蓝猫",
                avatar: "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba",
                birthday: "2022-08-20", arrivalDate: "2022-10-10",
                gender: .female, weight: 4.2, isNeutered: true,
                medicalHistory: "无重大病史",
                description: "米卡是一只非常文静的猫咪，喜欢在窗台晒太阳。",
                weightHistory: mikaHistory),
            Pet(id: pet3Id, name: "雪球", breed: "博美犬",
                avatar: "https://images.unsplash.com/photo-1583511655857-d19b40a7a54e",
                birthday: "2023-11-05", arrivalDate: "2024-01-20",
                gender: .male, weight: 3.1, isNeutered: false,
                medicalHistory: "无重大病史",
                description: "雪球精力旺盛，最喜欢玩球类玩具。",
                weightHistory: snowballHistory),
        ]
        
        self.expenses = [
            Expense(petId: pet1Id, category: .food, amount: 458.00, title: "进口天然粮 - 5kg", date: Date(), time: "14:30"),
            Expense(petId: pet2Id, category: .service, amount: 180.00, title: "全套美容护理", date: Date(), time: "11:15"),
            Expense(petId: pet1Id, category: .medical, amount: 320.00, title: "年度疫苗接种", date: calendar.date(byAdding: .day, value: -1, to: Date())!, time: "16:45")
        ]
        
        self.diaries = [
            DiaryEntry(petId: pet1Id, content: "今天带糯米去森林公园撒欢了！这是它今年第一次看到这么大的草坪，开心地跑得耳朵都飞起来了。春天真的来了。🌻", images: ["https://images.unsplash.com/photo-1537151608828-ea2b11777ee8", "https://images.unsplash.com/photo-1548199973-03cce0bbc87b"], location: "上海市 · 滨江森林公园", date: Date(), time: "14:30"),
            DiaryEntry(petId: pet2Id, content: "芝麻最近爱上了这个纸箱子，不管买什么玩具，它最后都只想钻进快递箱。这就是所谓的猫性吗？📦", images: ["https://images.unsplash.com/photo-1519052537078-e6302a4968d4"], location: "家中", date: calendar.date(byAdding: .day, value: -1, to: Date())!, time: "21:15")
        ]
        
        self.reminders = [
            Reminder(petId: pet1Id, title: "服用驱虫药", type: .deworm, date: Date(), time: "09:30", isCompleted: false, priority: .high),
            Reminder(petId: pet2Id, title: "晚餐 - 营养餐", type: .other, date: Date(), time: "18:00", isCompleted: false, priority: .medium),
            Reminder(petId: pet3Id, title: "晨间散步", type: .other, date: Date(), time: "07:15", isCompleted: true, priority: .low)
        ]

        self.userProfile = UserProfile(nickname: "铲屎官小李", bio: "爱宠人士 🐾 每天都是幸福的一天", avatarSystemIcon: "person.circle.fill")
    }

    // MARK: – Pet CRUD
    func addPet(_ pet: Pet) {
        pets.append(pet)
    }

    func updatePet(_ pet: Pet) {
        if let idx = pets.firstIndex(where: { $0.id == pet.id }) {
            pets[idx] = pet
        }
    }

    func deletePet(id: UUID) {
        pets.removeAll { $0.id == id }
    }

    func addWeightRecord(petId: UUID, weight: Double) {
        guard let idx = pets.firstIndex(where: { $0.id == petId }) else { return }
        let record = WeightRecord(date: Date(), weight: weight)
        pets[idx].weightHistory.append(record)
        pets[idx].weight = weight
    }
}
