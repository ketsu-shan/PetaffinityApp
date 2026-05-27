import SwiftUI

struct LedgerView: View {
    @ObservedObject var store: Store
    var onAddPet: () -> Void = {}
    @State private var showingAllExpenses = false
    @State private var isAddingExpense = false
    @State private var selectedExpense: Expense? = nil
    @State private var selectedPetFilter: UUID? = nil
    @State private var showingDeleteAlert = false
    @State private var expenseToDelete: Expense? = nil
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                if store.pets.isEmpty {
                    FirstPetEmptyStateScreen(
                        icon: "wallet.pass.fill",
                        title: "先添加一只宠物",
                        message: "账单需要关联到具体宠物。创建档案后，就可以记录食物、医疗、用品等开销。",
                        buttonTitle: "去添加宠物",
                        action: onAddPet
                    )
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 32) {
                        // Summary Card with integrated filter
                        SummaryCard(store: store, selectedPetFilter: $selectedPetFilter)
                            .padding(.horizontal)
                        
                        // Categories
                        VStack(alignment: .leading, spacing: 16) {
                            Text("支出分类")
                                .font(.system(size: 18, weight: .bold))
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(Expense.ExpenseCategory.allCases, id: \.self) { category in
                                        CategoryIcon(category: category)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        // Recent Transactions
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text(selectedPetFilter == nil ? "最近账单" : "筛选账单")
                                    .font(.system(size: 18, weight: .bold))
                                Spacer()
                                NavigationLink(destination: AllExpensesView(store: store)) {
                                    Text("全部")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(AppTheme.primary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(AppTheme.primaryDim.opacity(0.2))
                                        .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                let filteredExpenses = store.expenses.filter { expense in
                                    selectedPetFilter == nil || expense.petId == selectedPetFilter
                                }.sorted { $0.date > $1.date }
                                
                                ForEach(filteredExpenses.prefix(5)) { expense in
                                    TransactionRow(expense: expense, petName: store.pets.first(where: { $0.id == expense.petId })?.name ?? "未知", onDelete: {
                                        expenseToDelete = expense
                                        showingDeleteAlert = true
                                    }) {
                                        selectedExpense = expense
                                    }
                                }

                                if filteredExpenses.isEmpty {
                                    Text("暂无账单记录")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                        .padding(.top, 20)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 120)
                        }
                    }
                
                    // FAB
                    Button(action: { isAddingExpense = true }) {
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
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle("")
            .navigationBarHidden(true)
            .background(Color(hex: "F8FAF8").ignoresSafeArea())
            .alert("确定删除这笔账单吗？", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) {
                    expenseToDelete = nil
                }
                Button("删除", role: .destructive) {
                    if let expense = expenseToDelete {
                        store.expenses.removeAll { $0.id == expense.id }
                        expenseToDelete = nil
                    }
                }
            } message: {
                Text("账单删除后将无法找回。")
            }
            .sheet(isPresented: $isAddingExpense) {
                AddExpenseView(store: store)
            }
            .sheet(item: $selectedExpense) { expense in
                AddExpenseView(store: store, editingExpense: expense)
            }
            .onChange(of: store.pets) { pets in
                if let selectedPetFilter, !pets.contains(where: { $0.id == selectedPetFilter }) {
                    self.selectedPetFilter = nil
                }
            }
        }
    }
}

// MARK: - AllExpensesView

struct AllExpensesView: View {
    @ObservedObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State private var showingDeleteAlert = false
    @State private var expenseToDelete: Expense? = nil
    @State private var selectedExpense: Expense? = nil
    
    // Search & Filter State
    @State private var searchText = ""
    @State private var showingFilters = false
    @State private var tempPetFilter: UUID? = nil
    @State private var tempCategoryFilter: Expense.ExpenseCategory? = nil
    @State private var timeRange: TimeRange = .all
    
    // Final active filters
    @State private var activePetFilter: UUID? = nil
    @State private var activeCategoryFilter: Expense.ExpenseCategory? = nil
    @State private var activeTimeRange: TimeRange = .all

    enum TimeRange: String, CaseIterable {
        case all = "全部"
        case month1 = "近1个月"
        case month3 = "近3个月"
        case month6 = "近6个月"
    }

    private var filteredExpenses: [Expense] {
        store.expenses.filter { expense in
            let matchesSearch = searchText.isEmpty || expense.title.localizedCaseInsensitiveContains(searchText)
            let matchesPet = activePetFilter == nil || expense.petId == activePetFilter
            let matchesCategory = activeCategoryFilter == nil || expense.category == activeCategoryFilter
            
            var matchesTime = true
            if activeTimeRange != .all {
                let calendar = Calendar.current
                let now = Date()
                let months = activeTimeRange == .month1 ? -1 : (activeTimeRange == .month3 ? -3 : -6)
                if let startDate = calendar.date(byAdding: .month, value: months, to: now) {
                    matchesTime = expense.date >= startDate
                }
            }
            
            return matchesSearch && matchesPet && matchesCategory && matchesTime
        }
    }

    private var groupedExpenses: [(month: String, items: [Expense])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月"
        let grouped = Dictionary(grouping: filteredExpenses) { expense in
            formatter.string(from: expense.date)
        }
        return grouped.sorted { $0.key > $1.key }.map { (month: $0.key, items: $0.value.sorted { $1.date < $0.date }) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search Bar & Filter Button
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("搜索账单标题", text: $searchText)
                        .font(.system(size: 14))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.02), radius: 5)
                
                Button(action: { showingFilters = true }) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(AppTheme.primary)
                        .cornerRadius(12)
                }
            }
            .padding()
            .background(Color(hex: "F8FAF8"))
            
            // Active Filter Tags (Optional)
            if activePetFilter != nil || activeCategoryFilter != nil || activeTimeRange != .all {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if let petId = activePetFilter {
                            filterTag(text: store.pets.first { $0.id == petId }?.name ?? "宠物") { activePetFilter = nil }
                        }
                        if let cat = activeCategoryFilter {
                            filterTag(text: cat.rawValue) { activeCategoryFilter = nil }
                        }
                        if activeTimeRange != .all {
                            filterTag(text: activeTimeRange.rawValue) { activeTimeRange = .all }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 12)
                }
                .background(Color(hex: "F8FAF8"))
            }
            
            List {
                ForEach(groupedExpenses, id: \.month) { group in
                    Section(header: Text(group.month).font(.system(size: 12, weight: .bold)).foregroundColor(.gray)) {
                        ForEach(group.items) { expense in
                            TransactionRow(expense: expense, petName: store.pets.first(where: { $0.id == expense.petId })?.name ?? "未知", onDelete: {
                                expenseToDelete = expense
                                showingDeleteAlert = true
                            }) {
                                selectedExpense = expense
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                }
                
                if groupedExpenses.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 40))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("没有符合条件的账单")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("全部账单")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(hex: "F8FAF8"))
        .sheet(isPresented: $showingFilters) {
            FilterSheet(
                pets: store.pets,
                selectedPet: $tempPetFilter,
                selectedCategory: $tempCategoryFilter,
                selectedTimeRange: $timeRange,
                onApply: {
                    activePetFilter = tempPetFilter
                    activeCategoryFilter = tempCategoryFilter
                    activeTimeRange = timeRange
                }
            )
        }
        .alert("确定删除这笔账单吗？", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                if let expense = expenseToDelete {
                    store.expenses.removeAll { $0.id == expense.id }
                    expenseToDelete = nil
                }
            }
        } message: {
            Text("账单删除后将无法找回。")
        }
        .sheet(item: $selectedExpense) { expense in
            AddExpenseView(store: store, editingExpense: expense)
        }
    }
    
    private func filterTag(text: String, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.system(size: 11, weight: .bold))
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(AppTheme.primaryDim.opacity(0.4))
        .foregroundColor(AppTheme.onSurface)
        .cornerRadius(20)
    }
}

struct FilterSheet: View {
    @Environment(\.dismiss) var dismiss
    let pets: [Pet]
    @Binding var selectedPet: UUID?
    @Binding var selectedCategory: Expense.ExpenseCategory?
    @Binding var selectedTimeRange: AllExpensesView.TimeRange
    var onApply: () -> Void
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    // Time Section
                    VStack(alignment: .leading, spacing: 16) {
                        filterHeader(title: "下单时间")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(AllExpensesView.TimeRange.allCases, id: \.self) { range in
                                filterChip(text: range.rawValue, isSelected: selectedTimeRange == range) {
                                    selectedTimeRange = range
                                }
                            }
                        }
                    }
                    
                    // Pets Section
                    VStack(alignment: .leading, spacing: 16) {
                        filterHeader(title: "来源 (宠物)")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            filterChip(text: "全部宠物", isSelected: selectedPet == nil) {
                                selectedPet = nil
                            }
                            ForEach(pets) { pet in
                                filterChip(text: pet.name, isSelected: selectedPet == pet.id) {
                                    selectedPet = pet.id
                                }
                            }
                        }
                    }
                    
                    // Categories Section
                    VStack(alignment: .leading, spacing: 16) {
                        filterHeader(title: "常见类目")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            filterChip(text: "全部类目", isSelected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            ForEach(Expense.ExpenseCategory.allCases, id: \.self) { cat in
                                filterChip(text: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat) {
                                    selectedCategory = cat
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(24)
            }
            .background(Color(hex: "F8FAF8"))
            .navigationTitle("筛选账单")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("重置") {
                        selectedPet = nil
                        selectedCategory = nil
                        selectedTimeRange = .all
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("确定") {
                        onApply()
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.primary)
                }
            }
        }
    }
    
    private func filterHeader(title: String) -> some View {
        Text(title)
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.black)
    }
    
    private func filterChip(text: String, icon: String? = nil, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                Text(text)
                    .font(.system(size: 13, weight: isSelected ? .bold : .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppTheme.primaryDim.opacity(0.6) : Color.white)
            .foregroundColor(isSelected ? AppTheme.onSurface : .gray)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? AppTheme.primary : Color.clear, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.01), radius: 5)
        }
    }
}

// MARK: - Components (Previous code kept for reference or used)

struct SummaryCard: View {
    @ObservedObject var store: Store
    @Binding var selectedPetFilter: UUID?
    
    private var filteredExpenses: [Expense] {
        store.expenses.filter { selectedPetFilter == nil || $0.petId == selectedPetFilter }
    }
    
    private var totalBalance: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }
    
    private var yearlyTotal: Double {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        return filteredExpenses.filter { calendar.component(.year, from: $0.date) == currentYear }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var lastMonthComp: (Double, Bool) {
        let calendar = Calendar.current
        let now = Date()
        let thisMonth = calendar.component(.month, from: now)
        let thisYear = calendar.component(.year, from: now)
        
        let lastMonthDate = calendar.date(byAdding: .month, value: -1, to: now)!
        let lastMonth = calendar.component(.month, from: lastMonthDate)
        let lastYear = calendar.component(.year, from: lastMonthDate)
        
        let thisMonthTotal = filteredExpenses.filter { calendar.component(.month, from: $0.date) == thisMonth && calendar.component(.year, from: $0.date) == thisYear }.reduce(0) { $0 + $1.amount }
        let lastMonthTotal = filteredExpenses.filter { calendar.component(.month, from: $0.date) == lastMonth && calendar.component(.year, from: $0.date) == lastYear }.reduce(0) { $0 + $1.amount }
        
        let diff = thisMonthTotal - lastMonthTotal
        return (abs(diff), diff >= 0)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(selectedPetFilter == nil ? "合计" : (store.pets.first { $0.id == selectedPetFilter }?.name ?? "") + "的")总支出 (CNY)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.7))
                    Text("¥\(totalBalance, specifier: "%.2f")")
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(.white)
                }
                Spacer()
                
                // Pet Filter Menu
                Menu {
                    Button("全部宠物", action: { selectedPetFilter = nil })
                    Divider()
                    ForEach(store.pets) { pet in
                        Button(pet.name, action: { selectedPetFilter = pet.id })
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("上月对比")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.6))
                    Text("\(lastMonthComp.1 ? "+" : "-")¥\(lastMonthComp.0, specifier: "%.2f")")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("年度累计")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.6))
                    Text("¥\(yearlyTotal, specifier: "%.2f")")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(28)
        .background(
            LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(28)
    }
}

struct TransactionRow: View {
    let expense: Expense
    let petName: String
    let onDelete: () -> Void
    let onTap: () -> Void
    
    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MM月dd日"
        return f.string(from: expense.date)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.gray.opacity(0.05))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: expense.category.icon)
                        .foregroundColor(AppTheme.primary)
                        .font(.system(size: 16, weight: .bold))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.system(size: 14, weight: .bold))
                HStack(spacing: 6) {
                    Text(petName)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(AppTheme.primary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppTheme.primaryDim.opacity(0.4))
                        .cornerRadius(4)
                    Text("\(dateString) \(expense.time)")
                        .font(.system(size: 9))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("-¥\(expense.amount, specifier: "%.2f")")
                    .font(.system(size: 15, weight: .black))
                    .foregroundColor(.black.opacity(0.8))
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundColor(.gray.opacity(0.3))
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.01), radius: 8, x: 0, y: 4)
        .onTapGesture {
            onTap()
        }
    }
}

struct CategoryIcon: View {
    let category: Expense.ExpenseCategory
    
    var body: some View {
        VStack(spacing: 8) {
            Color.white
                .frame(width: 56, height: 56)
                .cornerRadius(20)
                .overlay(
                    Image(systemName: category.icon)
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.primary)
                )
                .shadow(color: Color.black.opacity(0.02), radius: 10)
            
            Text(category.rawValue)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
        }
    }
}

struct AddExpenseView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var store: Store
    var editingExpense: Expense?
    
    @State private var title: String = ""
    @State private var amount: String = ""
    @State private var category: Expense.ExpenseCategory = .food
    @State private var selectedPetId: UUID = UUID()
    @State private var date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("内容")) {
                    HStack {
                        Text("支出名称")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                        TextField("如：狗粮、医药费", text: $title)
                            .font(.system(size: 15))
                    }
                    
                    HStack {
                        Text("价格")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black.opacity(0.7))
                            .frame(width: 100, alignment: .leading)
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 15))
                    }
                }
                
                Section(header: Text("详情")) {
                    if store.pets.count > 1 {
                        Picker("所属宠物", selection: $selectedPetId) {
                            ForEach(store.pets) { pet in
                                Text(pet.name).tag(pet.id)
                            }
                        }
                    }
                    
                    Picker("支出分类", selection: $category) {
                        ForEach(Expense.ExpenseCategory.allCases, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    DatePicker("支出日期", selection: $date, displayedComponents: .date)
                }
            }
            .navigationTitle(editingExpense == nil ? "新增账单" : "编辑账单")
            .navigationBarItems(leading: Button("取消") { dismiss() }, trailing: Button("完成") {
                saveExpense()
            }.disabled(title.isEmpty || amount.isEmpty))
            .onAppear {
                if let expense = editingExpense {
                    title = expense.title
                    amount = String(expense.amount)
                    category = expense.category
                    selectedPetId = expense.petId
                    date = expense.date
                } else if let firstPet = store.pets.first {
                    selectedPetId = firstPet.id
                }
            }
        }
    }
    
    private func saveExpense() {
        let newExpense = Expense(
            petId: selectedPetId,
            category: category,
            amount: Double(amount) ?? 0.0,
            title: title,
            date: date,
            time: DateFormatter.localizedString(from: date, dateStyle: .none, timeStyle: .short)
        )
        if let editing = editingExpense {
            if let index = store.expenses.firstIndex(where: { $0.id == editing.id }) {
                store.expenses[index] = newExpense
            }
        } else {
            store.expenses.append(newExpense)
        }
        dismiss()
    }
}
