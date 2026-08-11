import SwiftUI
import SwiftData

struct CategoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TransactionCategory.sortOrder) private var categories: [TransactionCategory]

    @State private var currencyCode: String = AppSettings.currencyCode
    @State private var upiVPA: String = AppSettings.upiVPA
    @State private var showingAddCategory = false
    @State private var addCategoryKind: TransactionKind = .expense

    private var expenseCategories: [TransactionCategory] {
        categories.filter { $0.kind == .expense }
    }

    private var incomeCategories: [TransactionCategory] {
        categories.filter { $0.kind == .income }
    }

    var body: some View {
        List {
            Section("Currency") {
                Picker("Currency", selection: $currencyCode) {
                    ForEach(AppSettings.availableCurrencyCodes, id: \.self) { code in
                        Text(code).tag(code)
                    }
                }
                .onChange(of: currencyCode) {
                    AppSettings.currencyCode = currencyCode
                }
            }

            Section {
                TextField("yourname@bank", text: $upiVPA)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onChange(of: upiVPA) {
                        AppSettings.upiVPA = upiVPA
                    }
            } header: {
                Text("Your UPI ID")
            } footer: {
                Text("Used to generate payment request links you can share with friends on the Friends tab.")
            }

            categorySection(title: "Expense Categories", kind: .expense, items: expenseCategories)
            categorySection(title: "Income Categories", kind: .income, items: incomeCategories)
        }
        .navigationTitle("Categories")
        .sheet(isPresented: $showingAddCategory) {
            AddCategoryView(kind: addCategoryKind)
        }
    }

    private func categorySection(title: String, kind: TransactionKind, items: [TransactionCategory]) -> some View {
        Section {
            ForEach(items) { category in
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color(hex: category.colorHex).opacity(0.2))
                            .frame(width: 30, height: 30)
                        Image(systemName: category.symbolName)
                            .font(.system(size: 13))
                            .foregroundStyle(Color(hex: category.colorHex))
                    }
                    Text(category.name)
                    Spacer()
                    if category.isDefault {
                        Text("Default")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { offsets in
                delete(items: items, at: offsets)
            }

            Button {
                addCategoryKind = kind
                showingAddCategory = true
            } label: {
                Label("Add Category", systemImage: "plus.circle")
            }
        } header: {
            Text(title)
        }
    }

    private func delete(items: [TransactionCategory], at offsets: IndexSet) {
        for index in offsets {
            let category = items[index]
            guard !category.isDefault else { continue }
            modelContext.delete(category)
        }
        try? modelContext.save()
    }
}

private struct AddCategoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var existingCategories: [TransactionCategory]

    let kind: TransactionKind

    @State private var name = ""
    @State private var selectedSymbol = "tag.fill"
    @State private var selectedColorHex = "#34C759"

    private let symbolOptions = [
        "tag.fill", "cart.fill", "fork.knife", "car.fill", "bag.fill",
        "bolt.fill", "house.fill", "cross.case.fill", "gamecontroller.fill",
        "airplane", "banknote.fill", "laptopcomputer", "gift.fill",
        "chart.line.uptrend.xyaxis", "pawprint.fill", "book.fill",
        "graduationcap.fill", "heart.fill", "wrench.and.screwdriver.fill"
    ]

    private let colorOptions = [
        "#34C759", "#FF9500", "#007AFF", "#AF52DE", "#FFCC00",
        "#5856D6", "#FF2D55", "#FF3B30", "#00C7BE", "#8E8E93"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Category name", text: $name)
                }

                Section("Icon") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(symbolOptions, id: \.self) { symbol in
                            Image(systemName: symbol)
                                .font(.system(size: 18))
                                .frame(width: 40, height: 40)
                                .background(
                                    selectedSymbol == symbol
                                        ? Color(hex: selectedColorHex)
                                        : Color(hex: selectedColorHex).opacity(0.15)
                                )
                                .foregroundStyle(selectedSymbol == symbol ? .white : Color(hex: selectedColorHex))
                                .clipShape(Circle())
                                .onTapGesture { selectedSymbol = symbol }
                        }
                    }
                }

                Section("Color") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 36))], spacing: 12) {
                        ForEach(colorOptions, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Circle()
                                        .stroke(.primary, lineWidth: selectedColorHex == hex ? 2 : 0)
                                        .padding(-3)
                                )
                                .onTapGesture { selectedColorHex = hex }
                        }
                    }
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let maxOrder = existingCategories.filter { $0.kind == kind }.map(\.sortOrder).max() ?? 0
        let category = TransactionCategory(
            name: name.trimmingCharacters(in: .whitespaces),
            symbolName: selectedSymbol,
            colorHex: selectedColorHex,
            kind: kind,
            isDefault: false,
            sortOrder: maxOrder + 1
        )
        modelContext.insert(category)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        CategoriesView()
    }
    .modelContainer(for: [Transaction.self, TransactionCategory.self], inMemory: true)
}
