import SwiftUI

// MARK: - Pet Form (Add / Edit)

struct PetFormView: View {
    @ObservedObject var store: Store
    var existingPet: Pet?
    var onDismiss: () -> Void

    // Fields
    @State private var name: String = ""
    @State private var breed: String = ""
    @State private var birthday: String = ""
    @State private var arrivalDate: String = ""
    @State private var gender: Pet.Gender = .male
    @State private var weightText: String = ""
    @State private var isNeutered: Bool = false
    @State private var medicalHistory: String = ""
    @State private var description: String = ""
    @State private var avatar: String = ""

    // Validation
    @State private var showNameError: Bool = false

    private var isEditing: Bool { existingPet != nil }

    var body: some View {
        NavigationView {
            Form {
                // Basic Info
                Section(header: Text("基本信息")) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("昵称")
                            Text("*")
                                .foregroundColor(.red)
                                .font(.system(size: 12))
                            Spacer()
                            TextField("必填", text: $name)
                                .multilineTextAlignment(.trailing)
                                .onChange(of: name) { _ in
                                    if !name.isEmpty { showNameError = false }
                                }
                        }
                        if showNameError {
                            Text("请输入宠物昵称")
                                .font(.system(size: 12))
                                .foregroundColor(.red)
                        }
                    }

                    HStack {
                        Text("品种")
                        Spacer()
                        TextField("可不填", text: $breed)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }

                    Picker("性别", selection: $gender) {
                        ForEach(Pet.Gender.allCases, id: \.self) { g in
                            Text(g.rawValue).tag(g)
                        }
                    }

                    HStack {
                        Text("出生日期")
                        Spacer()
                        TextField("yyyy-MM-dd", text: $birthday)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }

                    HStack {
                        Text("入家日期")
                        Spacer()
                        TextField("yyyy-MM-dd", text: $arrivalDate)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }

                    HStack {
                        Text("头像链接")
                        Spacer()
                        TextField("https://...", text: $avatar)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                }

                // Health
                Section(header: Text("健康信息")) {
                    HStack {
                        Text("当前体重 (kg)")
                        Spacer()
                        TextField("0.0", text: $weightText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                            .foregroundColor(.gray)
                    }

                    Toggle("已绝育", isOn: $isNeutered)
                        .toggleStyle(SwitchToggleStyle(tint: AppTheme.primaryDark))

                    HStack {
                        Text("既往病史")
                        Spacer()
                        TextField("无重大病史", text: $medicalHistory)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(.gray)
                    }
                }

                // Description
                Section(header: Text("档案描述")) {
                    TextEditor(text: $description)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle(isEditing ? "修改宠物信息" : "添加宠物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { onDismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") { save() }
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.primaryDark)
                }
            }
            .onAppear { prefill() }
        }
    }

    private func prefill() {
        guard let pet = existingPet else { return }
        name = pet.name
        breed = pet.breed
        birthday = pet.birthday
        arrivalDate = pet.arrivalDate
        gender = pet.gender
        weightText = String(format: "%.1f", pet.weight)
        isNeutered = pet.isNeutered
        medicalHistory = pet.medicalHistory
        description = pet.description
        avatar = pet.avatar
    }

    private func save() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            showNameError = true
            return
        }

        let weight = Double(weightText) ?? existingPet?.weight ?? 0.0

        if var pet = existingPet {
            pet.name = name
            pet.breed = breed
            pet.birthday = birthday
            pet.arrivalDate = arrivalDate
            pet.gender = gender
            pet.weight = weight
            pet.isNeutered = isNeutered
            pet.medicalHistory = medicalHistory
            pet.description = description
            pet.avatar = avatar
            // Append weight record if changed
            if weight != existingPet?.weight {
                pet.weightHistory.append(WeightRecord(date: Date(), weight: weight))
            }
            store.updatePet(pet)
        } else {
            let newPet = Pet(
                name: name,
                breed: breed,
                avatar: avatar.isEmpty ? "https://images.unsplash.com/photo-1552053831-71594a27632d" : avatar,
                birthday: birthday.isEmpty ? "2023-01-01" : birthday,
                arrivalDate: arrivalDate.isEmpty ? "2023-01-01" : arrivalDate,
                gender: gender,
                weight: weight,
                isNeutered: isNeutered,
                medicalHistory: medicalHistory.isEmpty ? "无重大病史" : medicalHistory,
                description: description,
                weightHistory: weight > 0 ? [WeightRecord(date: Date(), weight: weight)] : []
            )
            store.addPet(newPet)
        }
        onDismiss()
    }
}
