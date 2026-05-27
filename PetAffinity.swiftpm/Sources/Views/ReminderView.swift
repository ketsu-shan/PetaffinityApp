import SwiftUI

struct ReminderView: View {
    @ObservedObject var store: Store
    var onAddPet: () -> Void = {}
    @State private var isAddingReminder = false
    @State private var selectedReminder: Reminder? = nil
    @State private var reminderToDelete: Reminder? = nil
    @State private var showingDeleteAlert = false
    @State private var selectedPetFilter: UUID? = nil
    
    private var filteredReminders: [Reminder] {
        store.reminders.filter { reminder in
            selectedPetFilter == nil || reminder.petId == selectedPetFilter
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                if store.pets.isEmpty {
                    FirstPetEmptyStateScreen(
                        icon: "bell.badge.fill",
                        title: "先添加一只宠物",
                        message: "提醒需要关联到具体宠物。创建档案后，就可以设置疫苗、驱虫、生日等事项。",
                        buttonTitle: "去添加宠物",
                        action: onAddPet
                    )
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitleWithFilter(title: "提醒", selectedPetFilter: $selectedPetFilter, store: store)
                            .padding(.horizontal)
                            .padding(.top, 46)
                            .padding(.bottom, 26)

                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                HStack(spacing: 12) {
                                    statBox(title: "今日待办", value: String(filteredReminders.filter { !$0.isCompleted }.count), icon: "bell.fill", color: AppTheme.primaryDim.opacity(0.3))
                                    statBox(title: "今日已完成", value: String(filteredReminders.filter { $0.isCompleted }.count), icon: "checkmark.circle.fill", color: .white)
                                        .shadow(color: Color.black.opacity(0.01), radius: 10)
                                }
                                .padding(.horizontal)

                                VStack(alignment: .leading, spacing: 20) {
                                    HStack {
                                        Text("待办事项")
                                            .font(.system(size: 20, weight: .bold))
                                        Spacer()
                                    }
                                    .padding(.horizontal)

                                    VStack(spacing: 16) {
                                        ForEach(filteredReminders) { reminder in
                                            ReminderRow(reminder: reminder, pet: store.pets.first { $0.id == reminder.petId }) {
                                                if let index = store.reminders.firstIndex(where: { $0.id == reminder.id }),
                                                   !store.reminders[index].isCompleted {
                                                    store.reminders[index].isCompleted = true
                                                    ReminderScheduler.shared.cancelNotification(for: reminder)
                                                    if let identifier = reminder.calendarEventIdentifier {
                                                        ReminderScheduler.shared.deleteCalendarEvent(identifier: identifier)
                                                    }
                                                }
                                            } onEdit: {
                                                selectedReminder = reminder
                                            } onDelete: {
                                                reminderToDelete = reminder
                                                showingDeleteAlert = true
                                            }
                                        }

                                        if filteredReminders.isEmpty {
                                            EmptyStateView(icon: "calendar.badge.clock", text: selectedPetFilter == nil ? "今日无提醒事项" : "当前宠物暂无提醒")
                                        }
                                    }
                                    .padding(.horizontal)
                                }

                                Spacer(minLength: 120)
                            }
                        }
                    }
                }
                
                if !store.pets.isEmpty {
                    Button(action: { isAddingReminder = true }) {
                        ReminderFABContent()
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .onChange(of: store.pets) { pets in
                if let selectedPetFilter, !pets.contains(where: { $0.id == selectedPetFilter }) {
                    self.selectedPetFilter = nil
                }
            }
        }
        .alert("确定删除这条提醒吗？", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) {
                reminderToDelete = nil
            }
            Button("删除", role: .destructive) {
                if let reminder = reminderToDelete {
                    ReminderScheduler.shared.cancelNotification(for: reminder)
                    if let identifier = reminder.calendarEventIdentifier {
                        ReminderScheduler.shared.deleteCalendarEvent(identifier: identifier)
                    }
                    store.reminders.removeAll { $0.id == reminder.id }
                    reminderToDelete = nil
                }
            }
        } message: {
            Text("删除后该提醒将失效。")
        }
        .sheet(isPresented: $isAddingReminder) {
            AddReminderView(store: store)
        }
        .sheet(item: $selectedReminder) { reminder in
            AddReminderView(store: store, editingReminder: reminder)
        }
    }
    
    private func statBox(title: String, value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.black.opacity(0.7))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                Text(value)
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.black)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color)
        .cornerRadius(16)
    }
}

struct ReminderRow: View {
    let reminder: Reminder
    let pet: Pet?
    let onToggle: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    private var isOverdue: Bool {
        !reminder.isCompleted && reminder.date < Date()
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Checkmark button
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .fill(reminder.isCompleted ? AppTheme.primary : Color.gray.opacity(0.05))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(reminder.isCompleted ? .white : .gray.opacity(0.3))
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(reminder.title)
                        .font(.system(size: 15, weight: .bold))
                        .strikethrough(reminder.isCompleted)
                        .foregroundColor(reminder.isCompleted ? .gray : .black)
                    
                    if isOverdue {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                        Text("逾期")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.red)
                    }
                }
                
                HStack(spacing: 6) {
                    if let pet {
                        CustomAvatarView(urlString: pet.avatar, data: pet.avatarData, size: 16)
                    }
                    
                    Text(pet?.name ?? "未知宠物")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.gray)
                }
            }
            .onTapGesture { onEdit() }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(reminder.time)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(isOverdue ? .red : .black)
                
                Text(reminder.frequency.rawValue)
                    .font(.system(size: 9, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isOverdue ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                    .foregroundColor(isOverdue ? .red : .gray)
                    .cornerRadius(4)
            }
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.4))
                    .padding(8)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 10)
    }
}

struct EmptyStateView: View {
    let icon: String
    let text: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.2))
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}

struct AddReminderView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: Store
    var editingReminder: Reminder?
    
    @State private var title: String = ""
    @State private var type: Reminder.ReminderType = .other
    @State private var date = Date()
    @State private var frequency: Reminder.Frequency = .daily
    @State private var selectedPetId: UUID = UUID()
    @State private var syncsToCalendar = false
    @State private var isSaving = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("提醒内容").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    if store.pets.count > 1 {
                        Picker(selection: $selectedPetId, label: Text("所属宠物").font(.system(size: 15, weight: .bold)).foregroundColor(.black.opacity(0.7)).frame(width: 100, alignment: .leading)) {
                            ForEach(store.pets) { pet in
                                Text(pet.name).tag(pet.id)
                            }
                        }
                    }
                    
                    HStack {
                        Text("提醒名称")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                        TextField("", text: $title)
                            .font(.system(size: 15))
                    }
                    
                    Picker(selection: $type, label: Text("提醒类型").font(.system(size: 15, weight: .bold)).foregroundColor(.black.opacity(0.7)).frame(width: 100, alignment: .leading)) {
                        ForEach(Reminder.ReminderType.allCases, id: \.self) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                }
                
                Section(header: Text("时间与周期").font(.system(size: 10, weight: .bold)).foregroundColor(.gray)) {
                    DatePicker(selection: $date, label: {
                        Text("提醒时间")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                    })
                    
                    Picker(selection: $frequency, label: Text("提醒频率").font(.system(size: 15, weight: .bold)).foregroundColor(.black.opacity(0.7)).frame(width: 100, alignment: .leading)) {
                        ForEach(Reminder.Frequency.allCases, id: \.self) { f in
                            Text(f.rawValue).tag(f)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section(footer: Text("保存后会请求通知权限，用于在锁屏和通知中心提醒你。开启同步后，也会把该提醒写入系统日历。").font(.system(size: 12))) {
                    Toggle(isOn: $syncsToCalendar) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("同步到系统日历")
                                .font(.system(size: 15, weight: .bold))
                            Text("可在 Apple 日历中查看，并跟随系统日历提醒。")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .navigationTitle(editingReminder == nil ? "新增提醒" : "编辑提醒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .foregroundColor(.gray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        Task {
                            await saveReminder()
                        }
                    }
                    .disabled(title.isEmpty || isSaving)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(title.isEmpty || isSaving ? .gray : AppTheme.primary)
                }
            }
            .onAppear {
                if let r = editingReminder {
                    title = r.title
                    type = r.type
                    date = r.date
                    frequency = r.frequency
                    selectedPetId = r.petId
                    syncsToCalendar = r.syncsToCalendar
                } else if let firstPet = store.pets.first {
                    selectedPetId = firstPet.id
                }
            }
        }
    }
    
    private func saveReminder() async {
        isSaving = true
        var newReminder = Reminder(
            id: editingReminder?.id ?? UUID(),
            petId: selectedPetId,
            title: title,
            type: type,
            date: date,
            time: DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .short),
            isCompleted: editingReminder?.isCompleted ?? false,
            frequency: frequency,
            syncsToCalendar: syncsToCalendar,
            calendarEventIdentifier: editingReminder?.calendarEventIdentifier
        )

        let petName = store.pets.first { $0.id == selectedPetId }?.name
        ReminderScheduler.shared.cancelNotification(for: newReminder)
        await ReminderScheduler.shared.scheduleNotification(for: newReminder, petName: petName)

        if syncsToCalendar {
            newReminder.calendarEventIdentifier = await ReminderScheduler.shared.syncCalendarEvent(
                for: newReminder,
                petName: petName,
                existingIdentifier: editingReminder?.calendarEventIdentifier
            )
        } else if let identifier = editingReminder?.calendarEventIdentifier {
            ReminderScheduler.shared.deleteCalendarEvent(identifier: identifier)
            newReminder.calendarEventIdentifier = nil
        }

        if let editing = editingReminder {
            if let index = store.reminders.firstIndex(where: { $0.id == editing.id }) {
                store.reminders[index] = newReminder
            }
        } else {
            store.reminders.append(newReminder)
        }
        isSaving = false
        dismiss()
    }
}

struct ReminderHeaderAvatar: View {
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

struct ReminderFABContent: View {
    var body: some View {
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
}
