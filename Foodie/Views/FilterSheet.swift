import SwiftUI

struct FilterSheet: View {
    @ObservedObject var viewModel: PlacesViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Sort") {
                    Picker("Sort", selection: $viewModel.query.sort) {
                        ForEach(PlacesQuery.SortOrder.allCases) { sort in
                            Text(sort.label).tag(sort)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Cuisine") {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2),
                        spacing: 8
                    ) {
                        ForEach(Cuisine.allCases) { c in
                            FilterChip(
                                label: c.label,
                                isOn: viewModel.query.cuisines.contains(c)
                            ) {
                                viewModel.toggle(cuisine: c)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Price") {
                    HStack(spacing: 8) {
                        ForEach(PriceTier.allCases) { tier in
                            FilterChip(
                                label: "\(tier.symbol)\n\(tier.label)",
                                isOn: viewModel.query.priceTiers.contains(tier),
                                multiLine: true
                            ) {
                                viewModel.toggle(price: tier)
                            }
                        }
                    }
                }

                Section("Trending") {
                    VStack(alignment: .leading) {
                        Text("Minimum trend score: \(viewModel.query.minTrendScore)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Slider(
                            value: Binding(
                                get: { Double(viewModel.query.minTrendScore) },
                                set: { viewModel.query.minTrendScore = Int($0) }
                            ),
                            in: 0...95,
                            step: 5
                        )
                        .tint(.black)
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear") { viewModel.clearFilters() }
                        .tint(.primary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Show \(viewModel.visiblePlaces.count) places") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .tint(.primary)
                }
            }
        }
    }
}

private struct FilterChip: View {
    let label: String
    let isOn: Bool
    var multiLine: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .multilineTextAlignment(.center)
                .font(.system(size: multiLine ? 12 : 14, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, multiLine ? 12 : 11)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isOn ? Color.black : Color(.secondarySystemBackground))
                )
                .foregroundStyle(isOn ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}
