import SwiftUI

struct LedgerView: View {
    @ObservedObject var store: Store
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                // Summary Card
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("本月总支出 (CNY)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.white.opacity(0.7))
                            Text("¥3,280.50")
                                .font(.system(size: 36, weight: .black))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.right")
                            Text("12%")
                        }
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())
                        .foregroundColor(.white)
                    }
                    
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("上月支出对比")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color.white.opacity(0.6))
                            Text("¥2,840.00")
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("年度累计支出")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color.white.opacity(0.6))
                            Text("¥18,420.00")
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(32)
                .background(
                    LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(32)
                .shadow(color: AppTheme.primary.opacity(0.3), radius: 20, x: 0, y: 10)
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
                        Text("最近账单")
                            .font(.system(size: 18, weight: .bold))
                        Spacer()
                        Text("导出报表")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    VStack(spacing: 16) {
                        Text("今天 · 6月20日")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        ForEach(store.expenses) { expense in
                            TransactionRow(expense: expense, petName: store.pets.first?.name ?? "")
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 120)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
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
                        .foregroundColor(AppTheme.onSurface)
                )
                .shadow(color: Color.black.opacity(0.02), radius: 10)
            
            Text(category.rawValue)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
        }
    }
}

struct TransactionRow: View {
    let expense: Expense
    let petName: String
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color.gray.opacity(0.05))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: expense.category.icon)
                        .foregroundColor(AppTheme.primary)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.system(size: 16, weight: .bold))
                HStack(spacing: 8) {
                    Text(petName)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppTheme.primary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppTheme.primaryDim.opacity(0.4))
                        .cornerRadius(4)
                    Text(expense.time)
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Text("-¥\(expense.amount, specifier: "%.2f")")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.red.opacity(0.8))
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.02), radius: 10, x: 0, y: 5)
    }
}
