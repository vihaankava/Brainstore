import SwiftUI

private struct ListAisleGroup: Identifiable {
    let aisle: String
    let items: [ListItem]
    var id: String { aisle }
}

/// The customer's shopping list, grouped by aisle, with a walking route.
struct MyListView: View {
    @EnvironmentObject var listStore: ShoppingListStore
    @State private var showRoute = false
    @State private var confirmClear = false

    private var groups: [ListAisleGroup] {
        Dictionary(grouping: listStore.items, by: \.aisle)
            .map { ListAisleGroup(aisle: $0.key, items: $0.value.sorted { $0.bin < $1.bin }) }
            .sorted { (Int($0.aisle) ?? 0) < (Int($1.aisle) ?? 0) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if listStore.items.isEmpty {
                    emptyState
                } else {
                    listContent
                }
            }
            .screenBackground()
            .navigationTitle("My List")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !listStore.items.isEmpty {
                        Menu {
                            Button("Remove checked items") { listStore.clearChecked() }
                            Button("Clear whole list", role: .destructive) { confirmClear = true }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                        .accessibilityLabel("List options")
                    }
                }
            }
            .confirmationDialog("Clear your whole list?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Clear list", role: .destructive) { listStore.clearAll() }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showRoute) {
                ShoppingRouteView(stops: listStore.buildRouteStops()) { showRoute = false }
            }
        }
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            Spacer()
            IconBadge(systemName: "list.bullet.clipboard.fill", color: AppRole.customer.color, size: 72)
            Text("Your list is empty")
                .font(.title3.bold())
            Text("Add products from the Browse tab, or ask the Project Guide and add the parts it suggests.")
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, BrainStoreSpacing.xLarge)
            Spacer()
        }
    }

    // MARK: - List

    private var listContent: some View {
        List {
            Section {
                summaryCard
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            ForEach(groups) { group in
                Section {
                    ForEach(group.items) { item in
                        row(item)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    listStore.remove(id: item.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    aisleHeader(group.aisle)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private var summaryCard: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            HStack {
                stat(value: "\(listStore.itemCount)", label: "Items")
                Divider().frame(height: 36).overlay(Color.white.opacity(0.35))
                stat(value: "\(listStore.aisleCount)", label: "Aisles")
                Divider().frame(height: 36).overlay(Color.white.opacity(0.35))
                stat(value: listStore.total.formatted(.currency(code: "USD")), label: "Estimated total")
            }

            Button {
                showRoute = true
            } label: {
                Label("Plan my route", systemImage: "map.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color.white)
                    .foregroundColor(AppRole.customer.color)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(listStore.pendingCount == 0)
            .opacity(listStore.pendingCount == 0 ? 0.6 : 1)
        }
        .foregroundColor(.white)
        .padding(BrainStoreSpacing.medium)
        .background(AppRole.customer.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.12), radius: 8, y: 3)
        .padding(.horizontal, 4)
    }

    private func stat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .opacity(0.9)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func aisleHeader(_ aisle: String) -> some View {
        let info = StoreLayout.aisle(for: aisle)
        return HStack(spacing: 8) {
            Image(systemName: info?.icon ?? "square.grid.2x2.fill")
                .foregroundColor(info?.color ?? BrainStoreColors.primary)
            Text("Aisle \(aisle) · \(info?.category ?? "Products")")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(BrainStoreColors.textPrimary)
        }
        .textCase(nil)
        .accessibilityAddTraits(.isHeader)
    }

    private func row(_ item: ListItem) -> some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            Button {
                withAnimation { listStore.toggleChecked(id: item.id) }
            } label: {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundColor(item.isChecked ? BrainStoreColors.success : BrainStoreColors.borderStrong)
                    .frame(width: BrainStoreSpacing.minTapTarget, height: BrainStoreSpacing.minTapTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isChecked ? "Uncheck \(item.name)" : "Check off \(item.name)")

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(item.isChecked ? BrainStoreColors.textSecondary : BrainStoreColors.textPrimary)
                    .strikethrough(item.isChecked)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Bin \(item.bin) · \((item.price * Double(item.quantity)).formatted(.currency(code: "USD")))")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }

            Spacer(minLength: 4)

            Stepper(
                value: Binding(
                    get: { item.quantity },
                    set: { listStore.setQuantity(id: item.id, to: $0) }
                ),
                in: 0...99
            ) {
                Text("×\(item.quantity)")
                    .font(.subheadline.weight(.bold))
            }
            .fixedSize()
            .accessibilityLabel("Quantity of \(item.name)")
        }
        .frame(minHeight: BrainStoreSpacing.minTapTarget)
    }
}
