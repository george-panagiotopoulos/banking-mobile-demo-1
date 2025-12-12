//
//  TransferView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct Recipient: Identifiable {
    let id = UUID()
    let name: String
    let accountNumber: String
    let avatar: String
    let isFrequent: Bool
}

struct TransferView: View {
    @Environment(\.dismiss) var dismiss
    @State private var amount: String = ""
    @State private var selectedRecipient: Recipient?
    @State private var note: String = ""
    @State private var transferType: TransferType = .domestic
    @State private var showRecipientSheet = false
    @State private var isProcessing = false
    @State private var showSuccess = false
    @State private var selectedAccount = "Checking Account"

    let accounts = ["Checking Account", "Savings Account", "Investment Account"]

    let recipients: [Recipient] = [
        Recipient(name: "Sarah Chen", accountNumber: "****5678", avatar: "person.circle.fill", isFrequent: true),
        Recipient(name: "Michael Torres", accountNumber: "****2341", avatar: "person.circle.fill", isFrequent: true),
        Recipient(name: "Emma Wilson", accountNumber: "****8901", avatar: "person.circle.fill", isFrequent: true),
        Recipient(name: "James Anderson", accountNumber: "****4567", avatar: "person.circle.fill", isFrequent: false),
        Recipient(name: "Lisa Martinez", accountNumber: "****7890", avatar: "person.circle.fill", isFrequent: false)
    ]

    enum TransferType: String, CaseIterable {
        case domestic = "Domestic"
        case external = "External"
        case international = "International"

        var icon: String {
            switch self {
            case .domestic: return "arrow.left.arrow.right"
            case .external: return "building.columns"
            case .international: return "globe"
            }
        }
    }

    var body: some View {
        ZStack {
            // Sci-fi background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.05, blue: 0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.cyan)
                        }

                        Spacer()

                        Text("Transfer Money")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Spacer()

                        // Placeholder for symmetry
                        Color.clear
                            .frame(width: 28, height: 28)
                    }
                    .padding(.horizontal)

                    // Transfer type selector
                    VStack(spacing: 12) {
                        Text("Transfer Type")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: 12) {
                            ForEach(TransferType.allCases, id: \.self) { type in
                                TransferTypeButton(
                                    type: type,
                                    isSelected: transferType == type
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        transferType = type
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Amount input
                    VStack(spacing: 12) {
                        Text("Amount")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack {
                            Text("$")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.cyan)

                            TextField("0", text: $amount)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .keyboardType(.decimalPad)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.cyan.opacity(0.3), lineWidth: 2)
                                )
                        )
                        .shadow(color: .cyan.opacity(0.2), radius: 10, x: 0, y: 5)

                        // Quick amount buttons
                        HStack(spacing: 12) {
                            ForEach(["100", "500", "1000", "5000"], id: \.self) { quickAmount in
                                Button(action: {
                                    withAnimation {
                                        amount = quickAmount
                                    }
                                }) {
                                    Text("$\(quickAmount)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.cyan)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 20)
                                                .fill(Color.cyan.opacity(0.1))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                                )
                                        )
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // From account
                    VStack(spacing: 12) {
                        Text("From Account")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Menu {
                            ForEach(accounts, id: \.self) { account in
                                Button(account) {
                                    selectedAccount = account
                                }
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(selectedAccount)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Available: $45,678.90")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }

                                Spacer()

                                Image(systemName: "chevron.down")
                                    .foregroundColor(.cyan)
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        }
                    }
                    .padding(.horizontal)

                    // Recipient selection
                    VStack(spacing: 12) {
                        Text("To Recipient")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if let recipient = selectedRecipient {
                            HStack {
                                Image(systemName: recipient.avatar)
                                    .font(.system(size: 32))
                                    .foregroundColor(.cyan)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        Circle()
                                            .fill(Color.cyan.opacity(0.2))
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(recipient.name)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text(recipient.accountNumber)
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }

                                Spacer()

                                Button(action: {
                                    showRecipientSheet = true
                                }) {
                                    Text("Change")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.cyan)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        } else {
                            Button(action: {
                                showRecipientSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "person.crop.circle.badge.plus")
                                        .font(.system(size: 24))
                                        .foregroundColor(.cyan)

                                    Text("Select Recipient")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.cyan)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                        )
                                )
                            }
                        }

                        // Frequent recipients
                        if selectedRecipient == nil {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Frequent Recipients")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.gray)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(recipients.filter { $0.isFrequent }) { recipient in
                                            FrequentRecipientButton(recipient: recipient) {
                                                withAnimation {
                                                    selectedRecipient = recipient
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Note field
                    VStack(spacing: 12) {
                        Text("Note (Optional)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        TextField("Add a note...", text: $note, axis: .vertical)
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                    .padding(.horizontal)

                    // Transfer button
                    Button(action: processTransfer) {
                        HStack {
                            if isProcessing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .black))
                            } else {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 20))
                                Text("Transfer Now")
                                    .font(.system(size: 18, weight: .bold))
                            }
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [.cyan, .blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .shadow(color: .cyan.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(amount.isEmpty || selectedRecipient == nil || isProcessing)
                    .opacity((amount.isEmpty || selectedRecipient == nil) ? 0.5 : 1)
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
                .padding(.top)
            }
        }
        .sheet(isPresented: $showRecipientSheet) {
            RecipientSelectionSheet(recipients: recipients, selectedRecipient: $selectedRecipient)
        }
        .overlay {
            if showSuccess {
                SuccessOverlay()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showSuccess = false
                            }
                            dismiss()
                        }
                    }
            }
        }
    }

    private func processTransfer() {
        isProcessing = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            withAnimation {
                showSuccess = true
            }
        }
    }
}

struct TransferTypeButton: View {
    let type: TransferView.TransferType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: type.icon)
                    .font(.system(size: 24))
                Text(type.rawValue)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(isSelected ? .black : .cyan)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.cyan : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}

struct FrequentRecipientButton: View {
    let recipient: Recipient
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: recipient.avatar)
                    .font(.system(size: 28))
                    .foregroundColor(.cyan)
                    .frame(width: 60, height: 60)
                    .background(
                        Circle()
                            .fill(Color.cyan.opacity(0.2))
                    )

                Text(recipient.name.split(separator: " ").first ?? "")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
            .frame(width: 80)
        }
    }
}

struct RecipientSelectionSheet: View {
    @Environment(\.dismiss) var dismiss
    let recipients: [Recipient]
    @Binding var selectedRecipient: Recipient?
    @State private var searchText = ""

    var filteredRecipients: [Recipient] {
        if searchText.isEmpty {
            return recipients
        }
        return recipients.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.15)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("Select Recipient")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
                .padding()

                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search recipients...", text: $searchText)
                        .foregroundColor(.white)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
                .padding(.horizontal)

                // Recipients list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredRecipients) { recipient in
                            Button(action: {
                                selectedRecipient = recipient
                                dismiss()
                            }) {
                                HStack {
                                    Image(systemName: recipient.avatar)
                                        .font(.system(size: 28))
                                        .foregroundColor(.cyan)
                                        .frame(width: 48, height: 48)
                                        .background(
                                            Circle()
                                                .fill(Color.cyan.opacity(0.2))
                                        )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(recipient.name)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                        Text(recipient.accountNumber)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }

                                    Spacer()

                                    if recipient.isFrequent {
                                        Image(systemName: "star.fill")
                                            .font(.system(size: 14))
                                            .foregroundColor(.yellow)
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.05))
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct SuccessOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)

                Text("Transfer Successful!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.2))
            )
        }
    }
}

#Preview {
    TransferView()
}
