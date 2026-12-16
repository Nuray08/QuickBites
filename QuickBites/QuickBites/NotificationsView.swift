import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var notifications: [NotificationItem] = []
    @State private var error: String?
    @State private var loading = false
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 12) {
                        if loading { ProgressView(settings.text("Loading notifications...")) }
                        if let error { Text(settings.text(error)).foregroundStyle(.red) }
                        if !loading && notifications.isEmpty && error == nil { EmptyStateView(message: settings.text("No notifications yet"), symbol: "bell") }
                        ForEach(notifications) { item in
                            Button { Task { await markRead(item.id) } } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: item.read ? "bell" : "bell.badge.fill").foregroundStyle(Color.accentCyan)
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(settings.notification(item)).foregroundStyle(.white).multilineTextAlignment(.leading)
                                        Text(item.createdAt.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.gray)
                                        if !item.read { Text(settings.text("Tap to mark as read")).font(.caption).foregroundStyle(Color.accentCyan) }
                                    }
                                    Spacer()
                                }.padding(16).background(Color.darkCard, in: RoundedRectangle(cornerRadius: 16))
                            }.disabled(item.read)
                        }
                    }.padding(20)
                }.refreshable { await load() }
            }.navigationTitle(settings.text("Notifications")).task { await load() }
        }
    }
    @MainActor private func load() async {
        loading = true; error = nil
        defer { loading = false }
        do { notifications = try await APIService.shared.notifications() }
        catch { self.error = error.localizedDescription }
    }
    @MainActor private func markRead(_ id: UUID) async {
        do { _ = try await APIService.shared.markNotificationRead(id); await load() }
        catch { self.error = error.localizedDescription }
    }
}

struct FeedbackView: View {
    @EnvironmentObject private var settings: AppSettings
    let orderId: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var rating = "HAPPY"
    @State private var comment = ""
    @State private var error: String?
    @State private var submitted = false
    @State private var submitting = false
    var body: some View {
        NavigationStack {
            Form {
                Picker(settings.text("How was your order?"), selection: $rating) {
                    Text(settings.text("Happy")).tag("HAPPY")
                    Text(settings.text("Neutral")).tag("NEUTRAL")
                    Text(settings.text("Sad")).tag("SAD")
                }.pickerStyle(.segmented)
                Section(settings.text("Comment")) { TextEditor(text: $comment).frame(minHeight: 120) }
                if let error { Text(settings.text(error)).foregroundStyle(.red) }
                Button(settings.text("Submit Feedback")) { Task { await submit() } }.disabled(submitting || comment.count > 2000)
            }
            .navigationTitle(settings.text("Feedback"))
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(settings.text("Close")) { dismiss() } } }
            .alert(settings.text("Thank you!"), isPresented: $submitted) { Button(settings.text("Done")) { dismiss() } }
        }
        .preferredColorScheme(.dark)
    }
    @MainActor private func submit() async {
        submitting = true; error = nil
        defer { submitting = false }
        do { _ = try await APIService.shared.submitFeedback(orderId: orderId, rating: rating, comment: comment); submitted = true }
        catch { self.error = error.localizedDescription }
    }
}
