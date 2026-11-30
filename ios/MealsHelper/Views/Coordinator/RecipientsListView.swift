import SwiftUI

struct RecipientsListView: View {
    @Environment(AppStore.self) private var store
    @State private var query = ""
    @State private var onlyReview = false

    private var filtered: [Recipient] {
        store.recipients
            .filter { !onlyReview || $0.needsReview }
            .filter {
                query.isEmpty
                    || $0.displayName.localizedCaseInsensitiveContains(query)
                    || $0.fullAddress.localizedCaseInsensitiveContains(query)
            }
            .sorted { $0.firstName < $1.firstName }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Filter", selection: $onlyReview) {
                        Text("All").tag(false)
                        Text("Needs review (\(store.recipientsNeedingReview.count))").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                ForEach(filtered) { r in
                    NavigationLink(value: RecipientRef(id: r.id)) {
                        RecipientRow(recipient: r)
                    }
                }
            }
            .overlay {
                if filtered.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
            .searchable(text: $query, prompt: "Name or address")
            .navigationTitle("Recipients")
            .refreshable { await store.reload() }
            .coordinatorDestinations()
        }
    }
}

struct RecipientRow: View {
    @Environment(AppStore.self) private var store
    var recipient: Recipient

    var body: some View {
        HStack(spacing: 12) {
            Avatar(initials: recipient.firstName.prefix(1) + recipient.lastInitial, size: 40, color: .gray)
            VStack(alignment: .leading, spacing: 3) {
                Text(recipient.displayName).font(.headline)
                Text(recipient.fullAddress).font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    ForEach(store.routes(containing: recipient.id)) { Pill(text: $0.name, color: Theme.accent) }
                    if recipient.needsReview {
                        Pill(text: "Needs review", icon: "exclamationmark.triangle.fill", color: Theme.attention)
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}
