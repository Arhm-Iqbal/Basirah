import SwiftUI

struct ReportFields: View {
    let step: ReportStep
    @Binding var draft: ReportDraft
    @Binding var errors: [ReportField: String]

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        switch step {
        case .onlineDetails:
            choices("Where online did this happen?", ReportDraft.platforms, $draft.onlinePlatform,
                    field: .onlinePlatform)
            FormField(label: "What kind of online harm was it?",
                      hint: "Choose every option that fits. You can pick “I am not sure”.",
                      error: errors[.onlineHarm], isGroup: true) {
                ChoiceGrid(options: ReportDraft.onlineHarmOptions, columns: 1,
                           isSelected: { draft.onlineHarms.contains($0) }) { harm in
                    if draft.onlineHarms.remove(harm) == nil {
                        draft.onlineHarms.insert(harm)
                    }
                    errors[.onlineHarm] = nil
                }
            }
            .id(ReportField.onlineHarm)
            line("Link to the post or message (optional)", $draft.onlineURL, field: .onlineURL, keyboard: .URL)
            line("Account or handle involved (optional)", $draft.onlineAccount, keyboard: .twitter)

        case .location:
            choices("What kind of place was it?", ReportDraft.placeKinds, $draft.locationKind,
                    field: .locationKind)
            line("Name of the place (optional)", $draft.locationName)
            line("Address or nearest intersection (optional)", $draft.locationAddress)
                .onChange(of: draft.locationAddress) { errors[.locationKind] = nil }

        case .peopleAndTiming:
            line("Who or what was targeted? (optional)", $draft.target,
                 hint: "A person, a building, a gathering. Whatever you can say.")
            long("What did the person or people do? (optional)", $draft.responsibleParty,
                 hint: "Describe what they did and said. Leave out how they looked, their background, or their faith. Basirah records behaviour, not appearance.")
            when("Date (optional)", add: "Add a date", remove: "Remove date", $draft.occurredOn,
                 showing: .date)
            when("Time (optional)", add: "Add a time", remove: "Remove time", $draft.occurredAt,
                 showing: .hourAndMinute)
            choices("Is this still happening?", ReportDraft.yesNo, $draft.stillHappening, columns: 3)
            choices("Were there witnesses?", ReportDraft.yesNo, $draft.witnesses, columns: 3)
            choices("Were any threats made?", ReportDraft.yesNo, $draft.threats, columns: 3)
            choices("Was a weapon involved?", ReportDraft.yesNo, $draft.weapon, columns: 3)

        case .whatHappened:
            long("What happened?", $draft.description,
                 hint: "What was said or done, and what happened just before and after. A few sentences is enough.",
                 field: .description, minHeight: 160)
            long("Anything else we should know? (optional)", $draft.otherDetails)

        case .review:
            Notice(text: "Sending isn’t available in this preview. Nothing you entered has left this device, and it is cleared when you close the report.")
            VStack(alignment: .leading, spacing: 12) {
                ForEach(draft.reviewRows) { row in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.label)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Brand.muted)
                        Text(row.value)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .surface()
        }
    }

    private func choices(_ label: String, _ options: [Choice], _ value: Binding<String>,
                         columns: Int = 2, field: ReportField? = nil) -> some View {
        FormField(label: label, error: field.flatMap { errors[$0] }, isGroup: true) {
            ChoiceGrid(options: options, columns: columns, isSelected: { value.wrappedValue == $0 }) { picked in
                value.wrappedValue = value.wrappedValue == picked ? "" : picked
                if let field { errors[field] = nil }
            }
        }
        .id(anchor(field, label))
    }

    private func line(_ label: String, _ text: Binding<String>, hint: String? = nil,
                      field: ReportField? = nil, keyboard: UIKeyboardType = .default) -> some View {
        let error = field.flatMap { errors[$0] }
        return FormField(label: label, hint: hint, error: error) {
            TextField(label, text: text, prompt: Text(""))
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .default ? .sentences : .never)
                .autocorrectionDisabled(keyboard != .default)
                .inputBox(invalid: error != nil)
                .accessibilityLabel(label)
                .accessibilityHint(hint ?? "")
        }
        .onChange(of: text.wrappedValue) {
            if let field { errors[field] = nil }
        }
        .id(anchor(field, label))
    }

    private func long(_ label: String, _ text: Binding<String>, hint: String? = nil,
                      field: ReportField? = nil, minHeight: CGFloat = 96) -> some View {
        let error = field.flatMap { errors[$0] }
        return FormField(label: label, hint: hint, error: error) {
            TextEditor(text: text)
                .scrollContentBackground(.hidden)
                .frame(minHeight: minHeight)
                .inputBox(invalid: error != nil, padding: 6)
                .accessibilityLabel(label)
                .accessibilityHint(hint ?? "")
        }
        .onChange(of: text.wrappedValue) {
            if let field { errors[field] = nil }
        }
        .id(anchor(field, label))
    }

    private func when(_ label: String, add: String, remove: String, _ value: Binding<Date?>,
                      showing components: DatePickerComponents) -> some View {
        // Only the day is capped at today: capping the time too would stop someone entering an
        // evening incident the next morning.
        let range = components == .date ? Date.distantPast...Date.now : Date.distantPast...Date.distantFuture
        let layout = typeSize > .xLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        return FormField(label: label, isGroup: true) {
            if let date = value.wrappedValue {
                layout {
                    DatePicker(label, selection: Binding(get: { date }, set: { value.wrappedValue = $0 }),
                               in: range, displayedComponents: components)
                        .labelsHidden()
                    Button { value.wrappedValue = nil } label: {
                        Text(remove)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .frame(minHeight: 44)
                            .background(.white, in: RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Button { value.wrappedValue = .now } label: {
                    Text(add).choice(selected: false)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func anchor(_ field: ReportField?, _ label: String) -> AnyHashable {
        field.map(AnyHashable.init) ?? AnyHashable(label)
    }
}
