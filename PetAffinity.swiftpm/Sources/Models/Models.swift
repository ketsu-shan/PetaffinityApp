import Foundation
import SwiftUI
import UIKit

struct WeightRecord: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    let date: Date
    let weight: Double
    var label: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日"
        return f.string(from: date)
    }
}

struct UserProfile: Identifiable, Codable {
    var id: UUID = UUID()
    var nickname: String
    var avatarURL: String
    var avatarData: Data?
}

struct Pet: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var breed: String
    var avatar: String
    var avatarData: Data?
    var birthday: String
    var arrivalDate: String 
    var gender: Gender
    var weight: Double
    var isNeutered: Bool
    var medicalHistory: String
    var description: String
    var weightHistory: [WeightRecord]
    
    init(id: UUID = UUID(), name: String, breed: String, avatar: String, avatarData: Data? = nil, birthday: String, arrivalDate: String, gender: Gender, weight: Double, isNeutered: Bool, medicalHistory: String, description: String, weightHistory: [WeightRecord] = []) {
        self.id = id
        self.name = name
        self.breed = breed
        self.avatar = avatar
        self.avatarData = avatarData
        self.birthday = birthday
        self.arrivalDate = arrivalDate
        self.gender = gender
        self.weight = weight
        self.isNeutered = isNeutered
        self.medicalHistory = medicalHistory
        self.description = description
        self.weightHistory = weightHistory
    }
    
    var companionshipDays: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let start = formatter.date(from: self.arrivalDate) {
            let components = Calendar.current.dateComponents([.year, .day], from: start, to: Date())
            let years = components.year ?? 0
            let days = components.day ?? 0
            if years >= 1 {
                return "\(years)年\(days)天"
            } else {
                return "\(days)天"
            }
        }
        return "0天"
    }
    
    var ageString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let birthDate = formatter.date(from: self.birthday) {
            let components = Calendar.current.dateComponents([.year, .month], from: birthDate, to: Date())
            let years = components.year ?? 0
            let months = components.month ?? 0
            if years >= 1 {
                return months > 0 ? "\(years)岁\(months)个月" : "\(years)岁"
            } else {
                return "\(months)个月"
            }
        }
        return "未知年龄"
    }
    
    enum Gender: String, Codable, CaseIterable {
        case male = "男孩"
        case female = "女孩"
    }
}

struct Expense: Identifiable, Hashable, Codable {
    let id: UUID
    var petId: UUID
    var category: ExpenseCategory
    var amount: Double
    var title: String
    var date: Date
    var time: String
    
    init(id: UUID = UUID(), petId: UUID, category: ExpenseCategory, amount: Double, title: String, date: Date, time: String) {
        self.id = id
        self.petId = petId
        self.category = category
        self.amount = amount
        self.title = title
        self.date = date
        self.time = time
    }
    
    enum ExpenseCategory: String, Codable, CaseIterable {
        case food = "食饮"
        case medical = "医疗"
        case supplies = "用品"
        case service = "服务"
        case other = "其它"
        
        var icon: String {
            switch self {
            case .food: return "shippingbox.fill"
            case .medical: return "stethoscope"
            case .supplies: return "bag"
            case .service: return "sparkles"
            case .other: return "ellipsis"
            }
        }
    }
}

struct DiaryEntry: Identifiable, Hashable, Codable {
    let id: UUID
    var petId: UUID
    var content: String
    var images: [String]
    var imageData: [Data]
    var location: String
    var date: Date
    var time: String
    
    init(id: UUID = UUID(), petId: UUID, content: String, images: [String], imageData: [Data] = [], location: String, date: Date, time: String) {
        self.id = id
        self.petId = petId
        self.content = content
        self.images = images
        self.imageData = imageData
        self.location = location
        self.date = date
        self.time = time
    }
}

struct Reminder: Identifiable, Hashable, Codable {
    let id: UUID
    var petId: UUID
    var title: String
    var type: ReminderType
    var date: Date
    var time: String
    var isCompleted: Bool
    var frequency: Frequency
    var syncsToCalendar: Bool
    var calendarEventIdentifier: String?
    
    enum Frequency: String, Codable, CaseIterable {
        case once = "仅一次"
        case daily = "每天"
        case weekly = "每周"
        case monthly = "每月"
        case quarterly = "每季度"
        case yearly = "每年"
    }
    
    init(id: UUID = UUID(), petId: UUID, title: String, type: ReminderType, date: Date, time: String, isCompleted: Bool, frequency: Frequency, syncsToCalendar: Bool = false, calendarEventIdentifier: String? = nil) {
        self.id = id
        self.petId = petId
        self.title = title
        self.type = type
        self.date = date
        self.time = time
        self.isCompleted = isCompleted
        self.frequency = frequency
        self.syncsToCalendar = syncsToCalendar
        self.calendarEventIdentifier = calendarEventIdentifier
    }
    
    enum ReminderType: String, Codable, CaseIterable {
        case food = "喂食"
        case medical = "防虫"
        case supplies = "洗澡"
        case other = "其它"
    }

    enum CodingKeys: String, CodingKey {
        case id
        case petId
        case title
        case type
        case date
        case time
        case isCompleted
        case frequency
        case syncsToCalendar
        case calendarEventIdentifier
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        petId = try container.decode(UUID.self, forKey: .petId)
        title = try container.decode(String.self, forKey: .title)
        type = try container.decode(ReminderType.self, forKey: .type)
        date = try container.decode(Date.self, forKey: .date)
        time = try container.decode(String.self, forKey: .time)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        frequency = try container.decode(Frequency.self, forKey: .frequency)
        syncsToCalendar = try container.decodeIfPresent(Bool.self, forKey: .syncsToCalendar) ?? false
        calendarEventIdentifier = try container.decodeIfPresent(String.self, forKey: .calendarEventIdentifier)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(petId, forKey: .petId)
        try container.encode(title, forKey: .title)
        try container.encode(type, forKey: .type)
        try container.encode(date, forKey: .date)
        try container.encode(time, forKey: .time)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(frequency, forKey: .frequency)
        try container.encode(syncsToCalendar, forKey: .syncsToCalendar)
        try container.encodeIfPresent(calendarEventIdentifier, forKey: .calendarEventIdentifier)
    }
}

class Store: ObservableObject {
    @Published var pets: [Pet] {
        didSet { save() }
    }
    @Published var expenses: [Expense] {
        didSet { save() }
    }
    @Published var diaries: [DiaryEntry] {
        didSet { save() }
    }
    @Published var reminders: [Reminder] {
        didSet { save() }
    }
    
    @Published var userProfile: UserProfile {
        didSet { save() }
    }
    
    private static let legacyStorageKey = "PetAffinity.Store.v1"
    private static let storageFolderName = "PetAffinity"
    private static let imagesFolderName = "Images"
    private static let storeFileName = "store.json"
    private static let sampleUserNickname = "铲屎官小李"
    private static let sampleUserAvatarURL = "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d"
    
    private struct LoadedState {
        var pets: [Pet]
        var expenses: [Expense]
        var diaries: [DiaryEntry]
        var reminders: [Reminder]
        var userProfile: UserProfile
        var needsMigration: Bool
    }
    
    private struct LegacyState: Codable {
        var pets: [Pet]
        var expenses: [Expense]
        var diaries: [DiaryEntry]
        var reminders: [Reminder]
        var userProfile: UserProfile
    }
    
    private struct PersistedState: Codable {
        var pets: [PersistedPet]
        var expenses: [Expense]
        var diaries: [PersistedDiary]
        var reminders: [Reminder]
        var userProfile: PersistedUserProfile
    }
    
    private struct PersistedUserProfile: Codable {
        var id: UUID
        var nickname: String
        var avatarURL: String
        var avatarFileName: String?
        
        init(_ profile: UserProfile, avatarFileName: String?) {
            self.id = profile.id
            self.nickname = profile.nickname
            self.avatarURL = profile.avatarURL
            self.avatarFileName = avatarFileName
        }
        
        func model(avatarData: Data?) -> UserProfile {
            UserProfile(id: id, nickname: nickname, avatarURL: avatarURL, avatarData: avatarData)
        }
    }
    
    private struct PersistedPet: Codable {
        var id: UUID
        var name: String
        var breed: String
        var avatar: String
        var avatarFileName: String?
        var birthday: String
        var arrivalDate: String
        var gender: Pet.Gender
        var weight: Double
        var isNeutered: Bool
        var medicalHistory: String
        var description: String
        var weightHistory: [WeightRecord]
        
        init(_ pet: Pet, avatarFileName: String?) {
            self.id = pet.id
            self.name = pet.name
            self.breed = pet.breed
            self.avatar = pet.avatar
            self.avatarFileName = avatarFileName
            self.birthday = pet.birthday
            self.arrivalDate = pet.arrivalDate
            self.gender = pet.gender
            self.weight = pet.weight
            self.isNeutered = pet.isNeutered
            self.medicalHistory = pet.medicalHistory
            self.description = pet.description
            self.weightHistory = pet.weightHistory
        }
        
        func model(avatarData: Data?) -> Pet {
            Pet(
                id: id,
                name: name,
                breed: breed,
                avatar: avatar,
                avatarData: avatarData,
                birthday: birthday,
                arrivalDate: arrivalDate,
                gender: gender,
                weight: weight,
                isNeutered: isNeutered,
                medicalHistory: medicalHistory,
                description: description,
                weightHistory: weightHistory
            )
        }
    }
    
    private struct PersistedDiary: Codable {
        var id: UUID
        var petId: UUID
        var content: String
        var images: [String]
        var imageFileNames: [String]
        var location: String
        var date: Date
        var time: String
        
        init(_ diary: DiaryEntry, imageFileNames: [String]) {
            self.id = diary.id
            self.petId = diary.petId
            self.content = diary.content
            self.images = diary.images
            self.imageFileNames = imageFileNames
            self.location = diary.location
            self.date = diary.date
            self.time = diary.time
        }
        
        func model(imageData: [Data]) -> DiaryEntry {
            DiaryEntry(
                id: id,
                petId: petId,
                content: content,
                images: images,
                imageData: imageData,
                location: location,
                date: date,
                time: time
            )
        }
    }
    
    init() {
        if let state = Self.loadState() {
            self.pets = state.pets
            self.expenses = state.expenses
            self.diaries = state.diaries
            self.reminders = state.reminders
            self.userProfile = Self.cleanedProfile(state.userProfile)
            if state.needsMigration {
                save()
            }
            return
        }
        
        self.pets = []
        self.expenses = []
        self.diaries = []
        self.reminders = []
        self.userProfile = Self.emptyUserProfile()
        save()
    }
    
    func deletePet(id petId: UUID) {
        pets.removeAll { $0.id == petId }
        expenses.removeAll { $0.petId == petId }
        diaries.removeAll { $0.petId == petId }
        reminders.removeAll { $0.petId == petId }
        save()
    }
    
    private static var storageDirectory: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(storageFolderName, isDirectory: true)
    }
    
    private static var imagesDirectory: URL? {
        storageDirectory?.appendingPathComponent(imagesFolderName, isDirectory: true)
    }
    
    private static var storeURL: URL? {
        storageDirectory?.appendingPathComponent(storeFileName)
    }
    
    private static func loadState() -> LoadedState? {
        if let storeURL, let data = try? Data(contentsOf: storeURL),
           let persisted = try? JSONDecoder().decode(PersistedState.self, from: data) {
            let pets = persisted.pets.map { pet in
                pet.model(avatarData: loadImage(named: pet.avatarFileName))
            }
            let diaries = persisted.diaries.map { diary in
                let data = diary.imageFileNames.compactMap { loadImage(named: $0) }
                return diary.model(imageData: data)
            }
            let profile = persisted.userProfile.model(
                avatarData: loadImage(named: persisted.userProfile.avatarFileName)
            )
            if isSeedState(pets: pets, expenses: persisted.expenses, diaries: diaries, reminders: persisted.reminders, profile: profile) {
                return LoadedState(
                    pets: [],
                    expenses: [],
                    diaries: [],
                    reminders: [],
                    userProfile: emptyUserProfile(),
                    needsMigration: true
                )
            }
            
            return LoadedState(
                pets: pets,
                expenses: persisted.expenses.filter { expense in pets.contains { $0.id == expense.petId } },
                diaries: diaries.filter { diary in pets.contains { $0.id == diary.petId } },
                reminders: persisted.reminders.filter { reminder in pets.contains { $0.id == reminder.petId } },
                userProfile: profile,
                needsMigration: false
            )
        }
        
        guard let legacyData = UserDefaults.standard.data(forKey: legacyStorageKey),
              let legacy = try? JSONDecoder().decode(LegacyState.self, from: legacyData) else {
            return nil
        }
        
        if isSeedState(pets: legacy.pets, expenses: legacy.expenses, diaries: legacy.diaries, reminders: legacy.reminders, profile: legacy.userProfile) {
            return LoadedState(
                pets: [],
                expenses: [],
                diaries: [],
                reminders: [],
                userProfile: emptyUserProfile(),
                needsMigration: true
            )
        }
        
        return LoadedState(
            pets: legacy.pets,
            expenses: legacy.expenses.filter { expense in legacy.pets.contains { $0.id == expense.petId } },
            diaries: legacy.diaries.filter { diary in legacy.pets.contains { $0.id == diary.petId } },
            reminders: legacy.reminders.filter { reminder in legacy.pets.contains { $0.id == reminder.petId } },
            userProfile: legacy.userProfile,
            needsMigration: true
        )
    }
    
    private static func emptyUserProfile() -> UserProfile {
        UserProfile(nickname: "", avatarURL: "")
    }
    
    private static func cleanedProfile(_ profile: UserProfile) -> UserProfile {
        if profile.nickname == sampleUserNickname && profile.avatarURL == sampleUserAvatarURL && profile.avatarData == nil {
            return emptyUserProfile()
        }
        return profile
    }
    
    private static func isSeedState(pets: [Pet], expenses: [Expense], diaries: [DiaryEntry], reminders: [Reminder], profile: UserProfile) -> Bool {
        let samplePetNames = Set(["布丁 (Pudding)", "米卡", "雪球"])
        return Set(pets.map(\.name)) == samplePetNames
            && expenses.count == 3
            && diaries.count == 2
            && reminders.count == 3
            && profile.nickname == sampleUserNickname
    }
    
    private func save() {
        guard let storageDirectory = Self.storageDirectory,
              let imagesDirectory = Self.imagesDirectory,
              let storeURL = Self.storeURL else {
            return
        }
        
        try? FileManager.default.createDirectory(
            at: storageDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try? FileManager.default.createDirectory(
            at: imagesDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        
        var usedImageFileNames = Set<String>()
        
        let persistedPets = pets.map { pet in
            let fileName = Self.fileName(prefix: "pet-\(pet.id.uuidString)-avatar", data: pet.avatarData, maxPixel: 512)
            if let fileName { usedImageFileNames.insert(fileName) }
            return PersistedPet(pet, avatarFileName: fileName)
        }
        
        let persistedDiaries = diaries.map { diary in
            let fileNames = diary.imageData.enumerated().compactMap { index, data in
                Self.saveImage(data, prefix: "diary-\(diary.id.uuidString)-\(index)", maxPixel: 1600)
            }
            usedImageFileNames.formUnion(fileNames)
            return PersistedDiary(diary, imageFileNames: fileNames)
        }
        let userAvatarFileName = Self.fileName(prefix: "user-\(userProfile.id.uuidString)-avatar", data: userProfile.avatarData, maxPixel: 512)
        if let userAvatarFileName { usedImageFileNames.insert(userAvatarFileName) }
        
        let state = PersistedState(
            pets: persistedPets,
            expenses: expenses,
            diaries: persistedDiaries,
            reminders: reminders,
            userProfile: PersistedUserProfile(
                userProfile,
                avatarFileName: userAvatarFileName
            )
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        guard let data = try? encoder.encode(state) else { return }
        try? data.write(to: storeURL, options: [.atomic])
        Self.removeUnusedImages(keeping: usedImageFileNames)
        UserDefaults.standard.removeObject(forKey: Self.legacyStorageKey)
    }
    
    private static func fileName(prefix: String, data: Data?, maxPixel: CGFloat) -> String? {
        guard let data else { return nil }
        return saveImage(data, prefix: prefix, maxPixel: maxPixel)
    }
    
    @discardableResult
    private static func saveImage(_ data: Data, prefix: String, maxPixel: CGFloat) -> String? {
        guard let imagesDirectory else { return nil }
        
        try? FileManager.default.createDirectory(
            at: imagesDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        
        let imageData = compressedImageData(from: data, maxPixel: maxPixel) ?? data
        let fileName = "\(prefix)-\(stableHash(for: imageData)).jpg"
        let url = imagesDirectory.appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: url.path) {
            return fileName
        }
        
        do {
            try imageData.write(to: url, options: [.atomic])
            return fileName
        } catch {
            return nil
        }
    }
    
    private static func loadImage(named fileName: String?) -> Data? {
        guard let fileName, let imagesDirectory else { return nil }
        return try? Data(contentsOf: imagesDirectory.appendingPathComponent(fileName))
    }
    
    private static func compressedImageData(from data: Data, maxPixel: CGFloat) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        
        let originalSize = image.size
        let longestSide = max(originalSize.width, originalSize.height)
        let scale = min(1, maxPixel / longestSide)
        let targetSize = CGSize(
            width: max(1, originalSize.width * scale),
            height: max(1, originalSize.height * scale)
        )
        
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resizedImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        
        return resizedImage.jpegData(compressionQuality: 0.82)
    }
    
    private static func stableHash(for data: Data) -> String {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in data {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return String(hash, radix: 16)
    }
    
    private static func removeUnusedImages(keeping usedFileNames: Set<String>) {
        guard let imagesDirectory,
              let files = try? FileManager.default.contentsOfDirectory(
                at: imagesDirectory,
                includingPropertiesForKeys: nil
              ) else {
            return
        }
        
        for file in files where !usedFileNames.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
