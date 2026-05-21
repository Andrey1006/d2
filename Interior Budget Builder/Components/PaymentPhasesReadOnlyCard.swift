import SwiftUI

struct PaymentPhasesReadOnlyCard: View {
    let title: String
    let subtitle: String?
    let phases: [RenovationPhase]
    let total: Decimal

    init(title: String, subtitle: String? = nil, phases: [RenovationPhase], total: Decimal) {
        self.title = title
        self.subtitle = subtitle
        self.phases = phases.sorted(by: { $0.sortOrder < $1.sortOrder })
        self.total = total
    }

    private var percentSum: Double {
        RenovationPhase.percentSum(phases)
    }

    var body: some View {
        IBBCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        if let subtitle {
                            Text(subtitle)
                                .font(.footnote)
                                .foregroundStyle(AppColors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 8)
                    Text("📅")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(Array(phases.enumerated()), id: \.element.id) { index, phase in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(phase.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                                if !phase.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text(phase.note)
                                        .font(.caption)
                                        .foregroundStyle(AppColors.textSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Text("\(Int(phase.percentOfTotal.rounded()))%")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(minWidth: 36, alignment: .trailing)

                            MoneyText(value: RenovationPhase.paymentAmount(for: phase, total: total))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AppColors.deepBlue)
                        }
                        .padding(.vertical, 4)
                        if index < phases.count - 1 {
                            Divider()
                        }
                    }
                }

                HStack {
                    Text("Percent total")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                    Spacer()
                    Text("\(Int(percentSum.rounded()))%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(abs(percentSum - 100) < 0.6 ? AppColors.success : AppColors.amber)
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
