import SwiftUI
import PhotosUI

struct AddPetView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: Store
    
    // Optional pet for editing mode
    var editingPet: Pet?
    
    @State private var name: String = ""
    @State private var breed: String = ""
    @State private var avatar: String = ""
    @State private var birthday = Date()
    @State private var arrivalDate = Date()
    @State private var gender: Pet.Gender = .male
    @State private var weight: String = ""
    @State private var isNeutered: Bool = false
    @State private var description: String = ""
    @State private var medicalHistory: String = ""
    
    // Validation
    @State private var showNameError: Bool = false
    @State private var showAvatarError = false
    @State private var showingBirthdayAlert = false
    @State private var newlyCreatedPetId: UUID? = nil
    
    // For Photo Picking
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .center, spacing: 16) {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            ZStack {
                                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                } else if !avatar.isEmpty {
                                    AsyncImage(url: URL(string: avatar)) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        Color.gray.opacity(0.1)
                                    }
                                } else {
                                    Circle()
                                        .fill(Color.gray.opacity(0.1))
                                        .overlay(Image(systemName: "camera.fill").foregroundColor(.gray))
                                }
                            }
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(AppTheme.primary, lineWidth: 2))
                        }
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    selectedImageData = data
                                }
                            }
                        }
                        
                        Text("点击更换头像")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppTheme.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("详细资料").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            HStack(spacing: 2) {
                                Text("昵称")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.black.opacity(0.7))
                                Text("*")
                                    .foregroundColor(.red)
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .frame(width: 100, alignment: .leading)
                            
                            TextField("", text: $name)
                                .font(.system(size: 15))
                                .onChange(of: name) { _ in
                                    if !name.isEmpty { showNameError = false }
                                }
                        }
                        if showNameError {
                            Text("宠物昵称为必填项")
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                                .padding(.leading, 100)
                        }
                    }
                    
                    HStack {
                        Text("品种")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                        TextField("", text: $breed)
                            .font(.system(size: 15))
                    }
                    
                    Picker(selection: $gender, label: Text("性别").font(.system(size: 15, weight: .bold)).foregroundColor(.black.opacity(0.7)).frame(width: 100, alignment: .leading)) {
                        Text("男孩").tag(Pet.Gender.male)
                        Text("女孩").tag(Pet.Gender.female)
                    }
                    .pickerStyle(.menu)
                    .accentColor(.primary)
                }
                
                Section(header: Text("重要日期").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    DatePicker(selection: $birthday, displayedComponents: .date) {
                        Text("生日")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                    }
                    
                    DatePicker(selection: $arrivalDate, displayedComponents: .date) {
                        Text("到家日期")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                    }
                }
                
                Section(header: Text("健康动态").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    HStack {
                        Text("体重")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                        TextField("0.0", text: $weight)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 15))
                        Text("kg")
                            .font(.system(size: 15, weight: .bold))
                    }
                    
                    Toggle(isOn: $isNeutered) {
                        Text("是否绝育")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                    }
                    
                    HStack(alignment: .top) {
                        Text("过往病史")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                            .padding(.top, 8)
                        TextEditor(text: $medicalHistory)
                            .font(.system(size: 15))
                            .frame(minHeight: 60)
                    }
                }
                
                Section(header: Text("备注").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    TextEditor(text: $description)
                        .font(.system(size: 15))
                        .frame(minHeight: 100)
                        .overlay(
                            Group {
                                if description.isEmpty {
                                    Text("记录一下关于它的特别点滴...")
                                        .font(.system(size: 15))
                                        .foregroundColor(.gray.opacity(0.4))
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 8)
                                }
                            }
                            , alignment: .topLeading
                        )
                }
            }
            .navigationTitle(editingPet == nil ? "新增宠物" : "编辑档案")
            .navigationBarItems(
                leading: Button("取消") { dismiss() }.font(.system(size: 14, weight: .medium)),
                trailing: Button("完成") {
                    savePet()
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppTheme.primary)
            )
            .onAppear {
                if let pet = editingPet {
                    loadPet(pet)
                }
            }
            .alert("请选择宠物头像", isPresented: $showAvatarError) {
                Button("好", role: .cancel) { }
            }
            .alert("已保存宠物信息", isPresented: $showingBirthdayAlert) {
                Button("需要提醒") {
                    createBirthdayReminder()
                    dismiss()
                }
                Button("不需要", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("是否为它添加每年的生日提醒事项？")
            }
        }
    }
    
    private func loadPet(_ pet: Pet) {
        name = pet.name
        breed = pet.breed
        avatar = pet.avatar
        gender = pet.gender
        weight = String(pet.weight)
        isNeutered = pet.isNeutered
        description = pet.description
        medicalHistory = pet.medicalHistory
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        selectedImageData = pet.avatarData
        birthday = formatter.date(from: pet.birthday) ?? Date()
        arrivalDate = formatter.date(from: pet.arrivalDate) ?? Date()
    }
    
    private func savePet() {
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            showNameError = true
            return
        }
        
        if selectedImageData == nil && avatar.isEmpty {
            showAvatarError = true
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        let newWeight = Double(weight) ?? 0.0
        var newWeightHistory = editingPet?.weightHistory ?? []
        
        // Add to history if weight changed or new pet
        if editingPet == nil || newWeight != editingPet?.weight {
            newWeightHistory.append(WeightRecord(date: Date(), weight: newWeight))
        }
        
        let newPet = Pet(
            id: editingPet?.id ?? UUID(),
            name: name,
            breed: breed,
            avatar: avatar.isEmpty ? "https://images.unsplash.com/photo-1543466835-00a7907e9de1" : avatar,
            avatarData: selectedImageData,
            birthday: formatter.string(from: birthday),
            arrivalDate: formatter.string(from: arrivalDate),
            gender: gender,
            weight: newWeight,
            isNeutered: isNeutered,
            medicalHistory: medicalHistory,
            description: description,
            weightHistory: newWeightHistory
        )
        
        if let editing = editingPet {
            if let index = store.pets.firstIndex(where: { $0.id == editing.id }) {
                store.pets[index] = newPet
            }
            dismiss()
        } else {
            store.pets.append(newPet)
            newlyCreatedPetId = newPet.id
            showingBirthdayAlert = true
        }
    }
    
    private func createBirthdayReminder() {
        guard let petId = newlyCreatedPetId else { return }
        
        let reminder = Reminder(
            petId: petId,
            title: "\(name)的生日",
            type: .other,
            date: birthday,
            time: "09:00",
            isCompleted: false,
            frequency: .yearly
        )
        store.reminders.append(reminder)
        Task {
            await ReminderScheduler.shared.scheduleNotification(for: reminder, petName: name)
        }
    }
}
