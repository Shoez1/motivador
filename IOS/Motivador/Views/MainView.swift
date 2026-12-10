import SwiftUI

struct MainView: View {
    @StateObject private var viewModel = MainViewModel()
    @AppStorage("show_refresh_button") private var showRefreshButton = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var showSettings = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header

                    if viewModel.isLoading {
                        loadingCard
                            .padding(.top, 24)
                    } else {
                        PhraseCard(
                            phrase: viewModel.latestPhrase,
                            meta: viewModel.latestPhrase.map { phrase in
                                let label = BrasiliaTime.periodLabel(phrase.periodo)
                                return phrase.tipo == "local"
                                    ? "\(label) • Conteúdo local"
                                    : label
                            } ?? "",
                            onAuthorTap: openAuthor
                        )
                        .padding(.top, 24)
                    }

                    if showRefreshButton {
                        syncButton
                            .padding(.top, 8)
                    }

                    if !viewModel.statusMessage.isEmpty {
                        Text(viewModel.statusMessage)
                            .font(.system(size: 13))
                            .foregroundColor(viewModel.isError ? Theme.evening : Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                    }

                    if !viewModel.previousPhrases.isEmpty {
                        Text(L10n.historyTitle)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                            .padding(.top, 32)

                        VStack(spacing: 0) {
                            ForEach(viewModel.previousPhrases) { phrase in
                                HistoryRow(phrase: phrase, onAuthorTap: openAuthor)
                                    .padding(.top, 12)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .refreshable {
                await viewModel.sync(force: true, initiatedByUser: true)
            }
        }
        .task {
            await viewModel.start()
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .active:
                Task { await viewModel.appBecameActive() }
            case .background:
                BackgroundRefresh.schedule()
            default:
                break
            }
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                SettingsView()
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            Text(L10n.titleTodayPhrase)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.textPrimary)

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.settings)
        }
    }

    private var loadingCard: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(Theme.accent)
            Text(L10n.waiting)
                .font(.system(size: 20))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
    }

    private var syncButton: some View {
        Button {
            Task { await viewModel.sync(force: true, initiatedByUser: true) }
        } label: {
            Text(viewModel.isSyncing ? L10n.syncing : L10n.syncNow)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(viewModel.isSyncing ? Theme.textSecondary : Theme.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isSyncing)
    }

    private func openAuthor(_ author: String) {
        guard !author.isEmpty else { return }
        var components = URLComponents(string: "https://www.google.com/search")
        components?.queryItems = [URLQueryItem(name: "q", value: author)]
        if let url = components?.url {
            openURL(url)
        }
    }
}

private struct PhraseCard: View {
    let phrase: Phrase?
    let meta: String
    let onAuthorTap: (String) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(phrase?.texto ?? L10n.waiting)
                .font(.system(size: 20))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .frame(maxWidth: .infinity)

            if let phrase, !phrase.displayAuthor.isEmpty {
                Button {
                    onAuthorTap(phrase.displayAuthor)
                } label: {
                    Text("- \(phrase.displayAuthor)")
                        .font(.system(size: 16))
                        .italic()
                        .underline()
                        .foregroundColor(Theme.accent)
                        .multilineTextAlignment(.center)
                }
                .buttonStyle(.plain)
            }

            if !meta.isEmpty {
                Text(meta)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}

private struct HistoryRow: View {
    let phrase: Phrase
    let onAuthorTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(phrase.texto)
                .font(.system(size: 16))
                .foregroundColor(Theme.textPrimary)
                .lineSpacing(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            if !phrase.displayAuthor.isEmpty {
                Button {
                    onAuthorTap(phrase.displayAuthor)
                } label: {
                    Text("- \(phrase.displayAuthor)")
                        .font(.system(size: 14))
                        .italic()
                        .underline()
                        .foregroundColor(Theme.accent)
                }
                .buttonStyle(.plain)
            }

            Text(meta)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
    }

    private var meta: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "dd/MM HH:mm"
        let when = formatter.string(from: phrase.receivedAt)
        return "\(BrasiliaTime.periodLabel(phrase.periodo)) • \(phrase.tipo) • \(when)"
    }
}
