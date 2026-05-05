import SwiftUI
import UIKit

struct IBBTextField: View {
    var title: String? = nil
    var placeholder: String = ""
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            TextField(placeholder, text: $text)
                .focused($isFocused)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.body)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 22, alignment: .leading)
                .background(fieldBackground)
                .overlay(fieldBorder(focused: isFocused))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.88))
    }

    private func fieldBorder(focused: Bool) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(focused ? AppColors.softBlue : AppColors.borderSubtle, lineWidth: focused ? 2 : 1)
    }
}

struct IBBMultilineTextField: View {
    var title: String? = nil
    var placeholder: String = ""
    @Binding var text: String
    var minLines: Int = 3
    var maxLines: Int = 8

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            TextField(placeholder, text: $text, axis: .vertical)
                .focused($isFocused)
                .lineLimit(minLines ... maxLines)
                .textInputAutocapitalization(.sentences)
                .font(.body)
                .foregroundStyle(AppColors.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                .background(fieldBackground)
                .overlay(fieldBorder(focused: isFocused))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.white.opacity(0.88))
    }

    private func fieldBorder(focused: Bool) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(focused ? AppColors.softBlue : AppColors.borderSubtle, lineWidth: focused ? 2 : 1)
    }
}

struct IBBLabeledControl<Content: View>: View {
    let title: String
    @ViewBuilder private let content: () -> Content

    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.88))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppColors.borderSubtle, lineWidth: 1)
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
