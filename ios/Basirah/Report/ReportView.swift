import SwiftUI

struct ReportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft = ReportDraft()
    @State private var index: Int?
    @State private var errors: [ReportField: String] = [:]
    @State private var scroll: ScrollRequest?
    @State private var confirmingDiscard = false
    @AccessibilityFocusState private var headingFocused: Bool


    private var steps: [ReportStep] {
        draft.route.map(ReportStep.steps(for:)) ?? []
    }

    var body: some View {
        Page(scroll: scroll) {
            if let index, steps.indices.contains(index) {
                progress(index)
                ReportFields(step: steps[index], draft: $draft, errors: $errors)
                controls(steps[index])
            } else {
                start
            }
        }
        // A swipe back would otherwise throw away a half-written report, so leaving goes
        // through Cancel once there is anything to lose.
        .navigationBarBackButtonHidden(guarded)
        .toolbar {
            if guarded {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        if draft.hasAnswers {
                            confirmingDiscard = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Label("Cancel", systemImage: "xmark")
                    }
                }
            }
        }
        // An alert, not a confirmation dialog: from a toolbar button iOS 26 shows a dialog as a
        // popover without its cancel button.
        .alert("Discard this report?", isPresented: $confirmingDiscard) {
            Button("Discard report", role: .destructive) { dismiss() }
            Button("Keep writing", role: .cancel) {}
        } message: {
            Text("Nothing has been sent. Your answers will be cleared.")
        }
    }

    private var guarded: Bool {
        index != nil || draft.hasAnswers
    }

    @ViewBuilder private var start: some View {
        Wordmark(height: 44)
        PageTitle(text: Destination.report.title)
            .accessibilityFocused($headingFocused)
        Notice(text: "In immediate danger? Call 911. This form is for documentation, not emergency response.",
               kind: .urgent)
        Notice(text: "Sending isn’t available in this preview. You can go through the whole form, and nothing you enter leaves this device.")
        Text("Reports are anonymous. The form doesn’t ask for your name, email or contact details.")
            .font(.subheadline)
            .foregroundStyle(Brand.muted)

        FormField(label: "Where did this happen?", error: errors[.route], isGroup: true) {
            ForEach(IncidentRoute.allCases) { route in
                routeButton(route)
            }
        }
        .id(ReportField.route)

        Button(action: begin) {
            Text("Start this report").primaryAction()
        }
        .buttonStyle(.plain)
    }

    private func routeButton(_ route: IncidentRoute) -> some View {
        let selected = draft.route == route
        return Button {
            draft.route = route
            errors[.route] = nil
        } label: {
            HStack(spacing: 12) {
                Image(systemName: route == .online ? "globe" : "mappin.and.ellipse")
                    .font(.title3)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(route.title).font(.headline)
                    Text(route.detail).font(.subheadline)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .foregroundStyle(selected ? Color.white : Brand.teal)
            .background(selected ? Brand.teal : Color.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(route.title)
        .accessibilityHint(route.detail)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder private func progress(_ index: Int) -> some View {
        Text("Step \(index + 1) of \(steps.count)")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Brand.muted)
        PageTitle(text: steps[index].title)
            .accessibilityFocused($headingFocused)
        ProgressView(value: Double(index + 1), total: Double(steps.count))
            .tint(Brand.rust)
            .accessibilityHidden(true)
    }

    private func controls(_ step: ReportStep) -> some View {
        let layout = typeSize > .xLarge ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Button(action: back) {
                Text("Back").choice(selected: false, minHeight: 48, fill: true)
            }
            Button(action: step == .review ? { dismiss() } : next) {
                Text(step == .review ? "Close without sending" : "Next").primaryAction()
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .buttonStyle(.plain)
        .padding(.top, 8)
    }

    private func begin() {
        guard draft.route != nil else {
            fail([.route: "Choose where this happened."])
            return
        }
        move(to: 0)
    }

    private func next() {
        guard let index else { return }
        let found = draft.errors(for: steps[index])
        if found.isEmpty {
            move(to: index + 1)
        } else {
            fail(found)
        }
    }

    private func back() {
        guard let index else { return }
        move(to: index == 0 ? nil : index - 1)
    }

    private func move(to target: Int?) {
        errors = [:]
        index = target
        request(ScrollRequest.top)
        // VoiceOver ignores a focus request for a heading that has not been laid out yet.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            headingFocused = true
        }
    }

    private func fail(_ found: [ReportField: String]) {
        errors = found
        guard let first = ReportField.allCases.first(where: { found[$0] != nil }) else { return }
        request(first)
        AccessibilityNotification.Announcement(found[first] ?? "").post()
    }

    private func request(_ target: AnyHashable) {
        scroll = ScrollRequest(target: target, count: (scroll?.count ?? 0) + 1)
    }
}
