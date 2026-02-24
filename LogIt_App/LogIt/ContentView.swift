import SwiftUI

// App Themes

enum AppTheme: String, CaseIterable, Identifiable {
    case light = "light"
    case jadeMatcha = "jade"
    case dark = "dark"
    case pastelBlue = "pastelBlue"
    case pastelRedPink = "pastelRedPink"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .jadeMatcha: return "Jade"
        case .pastelBlue: return "Sky"
        case .pastelRedPink: return "Rose"
        }
    }
    
    var palette: ThemePalette {
        switch self {
        case .light:
            return ThemePalette(
                background: Color(red: 0.95, green: 0.95, blue: 0.97),
                surface: Color(red: 1.0, green: 1.0, blue: 1.0),
                surfaceBorder: Color(red: 0.0, green: 0.0, blue: 0.0).opacity(0.08),
                pillFill: Color(red: 0.0, green: 0.0, blue: 0.0).opacity(0.05),
                primaryText: Color(red: 0.0, green: 0.0, blue: 0.0),
                secondaryText: Color(red: 0.24, green: 0.24, blue: 0.26),
                shadow: Color(red: 0.0, green: 0.0, blue: 0.0).opacity(0.04)
            )
        case .jadeMatcha:
            return ThemePalette(
                background: Color(red: 0.92, green: 0.96, blue: 0.93),
                surface: Color(red: 0.85, green: 0.93, blue: 0.88),
                surfaceBorder: Color(red: 0.45, green: 0.65, blue: 0.52).opacity(0.25),
                pillFill: Color(red: 0.45, green: 0.65, blue: 0.52).opacity(0.15),
                primaryText: Color(red: 0.15, green: 0.28, blue: 0.20),
                secondaryText: Color(red: 0.35, green: 0.50, blue: 0.40),
                shadow: Color(red: 0.35, green: 0.50, blue: 0.40).opacity(0.12)
            )
        case .dark:
            return ThemePalette(
                background: Color(red: 0.11, green: 0.11, blue: 0.13),
                surface: Color(red: 0.18, green: 0.18, blue: 0.20),
                surfaceBorder: Color.white.opacity(0.08),
                pillFill: Color.white.opacity(0.08),
                primaryText: Color(red: 0.95, green: 0.95, blue: 0.96),
                secondaryText: Color(red: 0.65, green: 0.65, blue: 0.68),
                shadow: Color.black.opacity(0.4)
            )
        case .pastelBlue:
            return ThemePalette(
                background: Color(red: 0.91, green: 0.95, blue: 0.98),
                surface: Color(red: 0.82, green: 0.90, blue: 0.96),
                surfaceBorder: Color(red: 0.45, green: 0.65, blue: 0.88).opacity(0.3),
                pillFill: Color(red: 0.45, green: 0.65, blue: 0.88).opacity(0.2),
                primaryText: Color(red: 0.15, green: 0.28, blue: 0.45),
                secondaryText: Color(red: 0.35, green: 0.50, blue: 0.65),
                shadow: Color(red: 0.35, green: 0.50, blue: 0.70).opacity(0.15)
            )
        case .pastelRedPink:
            return ThemePalette(
                background: Color(red: 0.99, green: 0.94, blue: 0.95),
                surface: Color(red: 0.98, green: 0.88, blue: 0.91),
                surfaceBorder: Color(red: 0.85, green: 0.55, blue: 0.62).opacity(0.35),
                pillFill: Color(red: 0.85, green: 0.55, blue: 0.62).opacity(0.2),
                primaryText: Color(red: 0.45, green: 0.22, blue: 0.28),
                secondaryText: Color(red: 0.65, green: 0.42, blue: 0.48),
                shadow: Color(red: 0.70, green: 0.45, blue: 0.52).opacity(0.2)
            )
        }
    }
}

struct ThemePalette {
    let background: Color
    let surface: Color
    let surfaceBorder: Color
    let pillFill: Color
    let primaryText: Color
    let secondaryText: Color
    let shadow: Color
}


enum QuickAddChoice: Identifiable {
    case meal, workout, previous
    var id: Int { hashValue }
}

struct LogEntry: Identifiable, Codable, Equatable {
    enum Kind: String, Codable { case meal, workout }

    let id: UUID
    let date: Date
    let kind: Kind
    let name: String
    let calories: Int
    let breakdown: [StoredMealComponent]?
    
    init(id: UUID = UUID(), date: Date, kind: Kind, name: String, calories: Int, breakdown: [StoredMealComponent]? = nil) {
        self.id = id
        self.date = date
        self.kind = kind
        self.name = name
        self.calories = calories
        self.breakdown = breakdown
    }
}

struct StoredMealComponent: Equatable, Codable {
    let name: String
    let calories: Int
}

struct MealBreakdownItem: Identifiable {
    let id = UUID()
    var componentName: String
    var calories: String
}

// Landing View

struct ContentView: View {

    @State private var selectedDate = Date()

    @State private var showCalendarSheet = false
    @State private var showAddMenu = false
    @State private var activeChoice: QuickAddChoice? = nil

    @State private var tempName = ""
    @State private var tempCalories = ""

    @State private var useMealBreakdown = false
    @State private var mealBreakdownItems: [MealBreakdownItem] = []

    @State private var entries: [LogEntry] = []
    @State private var editingEntry: LogEntry? = nil
    @State private var showLoggingTips = false
    
    @AppStorage("appTheme") private var storedTheme: String = AppTheme.light.rawValue
    
    private var currentTheme: AppTheme {
        AppTheme(rawValue: storedTheme) ?? .light
    }
    
    private var palette: ThemePalette { currentTheme.palette }

    var body: some View {
        VStack(spacing: 14) {

            Button {
                showCalendarSheet = true
            } label: {
                daySummaryCard
            }
            .buttonStyle(.plain)

            bottomLoggerArea
        }
        .padding()
        .background(palette.background)
        .onAppear {
            entries = loadEntries()
        }
        .onChange(of: entries) { _, new in
            saveEntries(new)
        }

        .confirmationDialog(
            "Add to Log",
            isPresented: $showAddMenu
        ) {
            Button("Add Meal") { activeChoice = .meal }
            Button("Add Workout / Cardio") { activeChoice = .workout }
            Button("Choose from Previous") { activeChoice = .previous }
            Button("Cancel", role: .cancel) { }
        }

        .sheet(item: $activeChoice) { choice in
            addEntrySheet(for: choice)
        }
        
        .sheet(item: $editingEntry) { entry in
            editEntrySheet(entry: entry)
        }

        .sheet(isPresented: $showCalendarSheet) {
            NavigationStack {
                VStack(spacing: 12) {
                  
                    daySummaryCard
                        .padding(.horizontal)

                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding(.horizontal)

                    Spacer(minLength: 0)
                }
                .padding(.top, 10)
                .navigationTitle("Calendar")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { showCalendarSheet = false }
                    }
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }
}

// DataPersistence

private extension ContentView {

    static var entriesFileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("entries.json")
    }

    func loadEntries() -> [LogEntry] {
        guard FileManager.default.fileExists(atPath: Self.entriesFileURL.path) else { return [] }
        do {
            let data = try Data(contentsOf: Self.entriesFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decoded = try decoder.decode([LogEntry].self, from: data)
            return decoded
        } catch {
            return []
        }
    }

    func saveEntries(_ entries: [LogEntry]) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(entries)
            try data.write(to: Self.entriesFileURL)
        } catch { }
    }
}

// Determine Totals

private extension ContentView {

    var dayEntries: [LogEntry] {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }

    var consumedCalories: Int {
        dayEntries.filter { $0.kind == .meal }.reduce(0) { $0 + $1.calories }
    }

    var burnedCalories: Int {
        dayEntries.filter { $0.kind == .workout }.reduce(0) { $0 + $1.calories }
    }

    var netCalories: Int {
        consumedCalories - burnedCalories
    }

    var uniqueNames: [String] {
        Array(Set(entries.map { $0.name })).sorted()
    }


    func lastEntry(forName name: String) -> LogEntry? {
        entries
            .filter { $0.name == name }
            .max(by: { $0.date < $1.date })
    }
}

//UI Cards

private extension ContentView {

    var daySummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedDate.formatted(date: .complete, time: .omitted))
                        .font(.subheadline)
                        .foregroundColor(palette.secondaryText)

                    Text("Day Summary")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(palette.primaryText)
                }

                Spacer()

                Image(systemName: "calendar")
                    .font(.title3)
                    .foregroundColor(palette.secondaryText)
            }

            HStack(spacing: 12) {
                metricPill(title: "Consumed", value: consumedCalories, systemImage: "fork.knife")
                metricPill(title: "Burned", value: burnedCalories, systemImage: "flame")
                metricPill(title: "Net", value: netCalories, systemImage: "minus.forwardslash.plus")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(palette.surfaceBorder, lineWidth: 1)
        )
        .shadow(color: palette.shadow, radius: 10, x: 0, y: 4)
    }

    func metricPill(title: String, value: Int, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption)
                    .foregroundColor(palette.secondaryText)

                Text(title)
                    .font(.caption)
                    .foregroundColor(palette.secondaryText)
            }

            Text(value.formatted())
                .font(.headline)
                .foregroundColor(palette.primaryText)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.pillFill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    var bottomLoggerArea: some View {
        VStack(alignment: .leading, spacing: 10) {
            bottomLoggerHeader
            bottomLoggerContent
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(palette.surfaceBorder, lineWidth: 1)
        )
        .shadow(color: palette.shadow, radius: 10, x: 0, y: 4)
        .contentShape(Rectangle())
        .onTapGesture {
            showAddMenu = true
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                showLoggingTips = true
            } label: {
                Image(systemName: "info.circle.fill")
                    .font(.title2)
                    .foregroundColor(palette.secondaryText)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
            .padding(16)
        }
        .sheet(isPresented: $showLoggingTips) {
            loggingTipsSheet
        }
    }
    
    private var bottomLoggerHeader: some View {
        HStack {
            Text("Log for \(selectedDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.headline)
                .foregroundColor(palette.primaryText)
            Spacer()
            Menu {
                ForEach(AppTheme.allCases) { theme in
                    Button {
                        storedTheme = theme.rawValue
                    } label: {
                        HStack {
                            Text(theme.displayName)
                            if currentTheme == theme {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                Image(systemName: "paintpalette.fill")
                    .font(.title3)
                    .foregroundColor(palette.secondaryText)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
        }
    }
    
    @ViewBuilder
    private var bottomLoggerContent: some View {
        if dayEntries.isEmpty {
            Text("Tap anywhere here to add a meal or workout.")
                .foregroundColor(palette.secondaryText)
                .font(.subheadline)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            dayEntriesList
        }
    }
    
    private var dayEntriesList: some View {
        List {
            ForEach(dayEntries) { entry in
                dayEntryRow(entry)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollIndicators(.hidden)
    }
    
    private func dayEntryRow(_ entry: LogEntry) -> some View {
        HStack(spacing: 10) {
            Image(systemName: entry.kind == .meal ? "fork.knife" : "flame")
                .foregroundColor(palette.secondaryText)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(.subheadline)
                    .foregroundColor(palette.primaryText)
                Text(entry.kind == .meal ? "Meal" : "Workout")
                    .font(.caption)
                    .foregroundColor(palette.secondaryText)
            }

            Spacer()

            Text("\(entry.kind == .meal ? "+" : "-")\(entry.calories)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(palette.primaryText)
        }
        .padding(.vertical, 4)
        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
        .listRowBackground(Color.clear)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                deleteEntry(entry)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            Button {
                editingEntry = entry
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
    
    }
    
    private var loggingTipsSheet: some View {
        NavigationStack {
            List {
                Section {
                    Label("Check nutrition labels and log exact serving sizes.", systemImage: "list.bullet.rectangle")
                    Label("Weigh foods when possible for greater accuracy.", systemImage: "scalemass")
                    Label("Include oils, sauces, and beverages.", systemImage: "drop.fill")
                    Label("Log foods as you eat to avoid forgetting items.", systemImage: "clock.fill")
                    Label("When nutrition labels aren't available, weigh your portion and use AI to estimate calories (e.g., \"How many calories are in 100 g of cooked rice?\").", systemImage: "sparkles")
                    Label("Focus on long-term consistency over daily perfection.", systemImage: "chart.line.uptrend.xyaxis")
                } header: {
                    Text("How to log your food")
                }
            }
            .navigationTitle("Logging tips")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showLoggingTips = false }
                }
            }
        }
    }
}

// MARK: - Sheets

private extension ContentView {

    func addEntrySheet(for choice: QuickAddChoice) -> some View {
        switch choice {
        case .previous:
            return AnyView(previousList)
        case .meal:
            return AnyView(addFormSheet(title: "Add Meal", kind: .meal))
        case .workout:
            return AnyView(addFormSheet(title: "Add Workout", kind: .workout))
        }
    }

    func addFormSheet(title: String, kind: LogEntry.Kind) -> some View {
        NavigationStack {
            Form {
                Section(header: Text(kind == .meal ? "Meal" : "Workout")) {
                    TextField(kind == .meal ? "Meal name" : "Workout name", text: $tempName)
                    if kind != .meal {
                        TextField("Calories burned", text: $tempCalories)
                            .keyboardType(.numberPad)
                    } else {
                        if !useMealBreakdown {
                            TextField("Total calories", text: $tempCalories)
                                .keyboardType(.numberPad)
                        }
                    }
                }
                
                if kind == .meal {
                    Section {
                        Toggle("Break down meal (add parts)", isOn: $useMealBreakdown)
                            .onChange(of: useMealBreakdown) { _, use in
                                if use && mealBreakdownItems.isEmpty {
                                    mealBreakdownItems.append(MealBreakdownItem(componentName: "", calories: ""))
                                }
                                if !use { mealBreakdownItems.removeAll() }
                            }
                    }
                    
                    if useMealBreakdown {
                        Section(header: Text("Components"), footer: mealBreakdownFooter) {
                            ForEach(Array(mealBreakdownItems.enumerated()), id: \.element.id) { index, _ in
                                if index < mealBreakdownItems.count {
                                    HStack {
                                        TextField("e.g. Chicken", text: $mealBreakdownItems[index].componentName)
                                        TextField("Cal", text: $mealBreakdownItems[index].calories)
                                            .keyboardType(.numberPad)
                                            .frame(width: 60)
                                            .multilineTextAlignment(.trailing)
                                    }
                                }
                            }
                            .onDelete { indexSet in
                                mealBreakdownItems.remove(atOffsets: indexSet)
                            }
                            
                            Button {
                                mealBreakdownItems.append(MealBreakdownItem(componentName: "", calories: ""))
                            } label: {
                                Label("Add component", systemImage: "plus.circle.fill")
                            }
                        }
                    }
                }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        activeChoice = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { clearTemp() }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveEntry(kind: kind)
                    }
                    .disabled(!canSaveEntry(kind: kind))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    @ViewBuilder
    private var mealBreakdownFooter: some View {
        let total = mealBreakdownItems.compactMap { Int($0.calories) }.reduce(0, +)
        if useMealBreakdown && !mealBreakdownItems.isEmpty {
            Text("Total: \(total) cal")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
    
    private func canSaveEntry(kind: LogEntry.Kind) -> Bool {
        let nameOk = !tempName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if kind == .workout {
            return nameOk && Int(tempCalories) != nil
        }
        if kind == .meal {
            if useMealBreakdown {
                let total = mealBreakdownItems.compactMap { Int($0.calories) }.reduce(0, +)
                return nameOk && total > 0
            }
            return nameOk && Int(tempCalories) != nil
        }
        return nameOk
    }

    var previousList: some View {
        NavigationStack {
            List {
                if uniqueNames.isEmpty {
                    Text("No previous items yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(uniqueNames, id: \.self) { name in
                        Button(name) {
                            if let last = lastEntry(forName: name) {
                                entries.append(LogEntry(
                                    date: selectedDate,
                                    kind: last.kind,
                                    name: last.name,
                                    calories: last.calories,
                                    breakdown: last.breakdown
                                ))
                            }
                            activeChoice = nil
                        }
                    }
                }
            }
            .navigationTitle("Previous Items")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { activeChoice = nil }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    func saveEntry(kind: LogEntry.Kind) {
        let cals: Int
        if kind == .meal && useMealBreakdown && !mealBreakdownItems.isEmpty {
            cals = mealBreakdownItems.compactMap { Int($0.calories) }.reduce(0, +)
        } else {
            guard let parsed = Int(tempCalories) else { return }
            cals = parsed
        }
        let nameToSave = tempName.trimmingCharacters(in: .whitespacesAndNewlines)
        var breakdownToSave: [StoredMealComponent]? = nil
        if kind == .meal && useMealBreakdown && !mealBreakdownItems.isEmpty {
            let parts = mealBreakdownItems.compactMap { item -> StoredMealComponent? in
                guard let c = Int(item.calories), c > 0 else { return nil }
                let name = item.componentName.trimmingCharacters(in: .whitespacesAndNewlines)
                return name.isEmpty ? nil : StoredMealComponent(name: name, calories: c)
            }
            if !parts.isEmpty { breakdownToSave = parts }
        }
        entries.append(LogEntry(date: selectedDate, kind: kind, name: nameToSave, calories: cals, breakdown: breakdownToSave))
        activeChoice = nil
        // Clear form state after sheet has dismissed to avoid binding crashes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            clearTemp()
        }
    }

    func clearTemp() {
        tempName = ""
        tempCalories = ""
        useMealBreakdown = false
        mealBreakdownItems = []
    }
    
    func deleteEntry(_ entry: LogEntry) {
        entries.removeAll { $0.id == entry.id }
    }
    
    func editEntrySheet(entry: LogEntry) -> some View {
        NavigationStack {
            Form {
                Section(header: Text(entry.kind == .meal ? "Meal" : "Workout")) {
                    TextField(entry.kind == .meal ? "Meal name" : "Workout name", text: $tempName)
                    if entry.kind != .meal {
                        TextField("Calories burned", text: $tempCalories)
                            .keyboardType(.numberPad)
                    } else {
                        if !useMealBreakdown {
                            TextField("Total calories", text: $tempCalories)
                                .keyboardType(.numberPad)
                        }
                    }
                }
                
                if entry.kind == .meal {
                    Section {
                        Toggle("Break down meal (add parts)", isOn: $useMealBreakdown)
                            .onChange(of: useMealBreakdown) { _, use in
                                if use && mealBreakdownItems.isEmpty {
                                    mealBreakdownItems.append(MealBreakdownItem(componentName: "", calories: ""))
                                }
                                if !use { mealBreakdownItems.removeAll() }
                            }
                    }
                    
                    if useMealBreakdown {
                        Section(header: Text("Components"), footer: mealBreakdownFooter) {
                            ForEach(Array(mealBreakdownItems.enumerated()), id: \.element.id) { index, _ in
                                if index < mealBreakdownItems.count {
                                    HStack {
                                        TextField("e.g. Chicken", text: $mealBreakdownItems[index].componentName)
                                        TextField("Cal", text: $mealBreakdownItems[index].calories)
                                            .keyboardType(.numberPad)
                                            .frame(width: 60)
                                            .multilineTextAlignment(.trailing)
                                    }
                                }
                            }
                            .onDelete { indexSet in
                                mealBreakdownItems.remove(atOffsets: indexSet)
                            }
                            
                            Button {
                                mealBreakdownItems.append(MealBreakdownItem(componentName: "", calories: ""))
                            } label: {
                                Label("Add component", systemImage: "plus.circle.fill")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Entry")
            .onAppear {
                tempName = entry.name
                tempCalories = "\(entry.calories)"
                if let b = entry.breakdown, !b.isEmpty {
                    useMealBreakdown = true
                    mealBreakdownItems = b.map { MealBreakdownItem(componentName: $0.name, calories: "\($0.calories)") }
                } else {
                    useMealBreakdown = false
                    mealBreakdownItems = []
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        editingEntry = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { clearTemp() }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        updateEntry(entry)
                    }
                    .disabled(!canSaveEntry(kind: entry.kind))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
    
    func updateEntry(_ entry: LogEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        
        let cals: Int
        var breakdownToSave: [StoredMealComponent]? = nil
        
        if entry.kind == .meal && useMealBreakdown && !mealBreakdownItems.isEmpty {
            cals = mealBreakdownItems.compactMap { Int($0.calories) }.reduce(0, +)
            let parts = mealBreakdownItems.compactMap { item -> StoredMealComponent? in
                guard let c = Int(item.calories), c > 0 else { return nil }
                let name = item.componentName.trimmingCharacters(in: .whitespacesAndNewlines)
                return name.isEmpty ? nil : StoredMealComponent(name: name, calories: c)
            }
            if !parts.isEmpty { breakdownToSave = parts }
        } else if entry.kind == .meal {
            guard let parsed = Int(tempCalories) else { return }
            cals = parsed
        } else {
            guard let parsed = Int(tempCalories) else { return }
            cals = parsed
        }
        
        let nameToSave = tempName.trimmingCharacters(in: .whitespacesAndNewlines)
        entries[index] = LogEntry(
            id: entry.id,
            date: entry.date,
            kind: entry.kind,
            name: nameToSave,
            calories: cals,
            breakdown: breakdownToSave
        )
        editingEntry = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { clearTemp() }
    }
}
