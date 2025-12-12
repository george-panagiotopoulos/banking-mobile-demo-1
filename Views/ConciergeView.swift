import SwiftUI

struct ConciergeView: View {
    @StateObject private var viewModel = LifestyleViewModel()
    @Environment(\.dismiss) private var dismiss

    @State private var messageText = ""
    @State private var showRequestForm = false
    @State private var selectedRequestType: SimpleConciergeRequest.RequestType = .general
    @State private var selectedPriority: SimpleConciergeRequest.Priority = .medium
    @State private var requestDetails = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                conciergeHeader

                // Messages
                messagesScrollView

                // Input area
                messageInputArea
            }
        }
        .navigationTitle("24/7 Concierge")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRequestForm) {
            formalRequestForm
        }
        .onAppear {
            // Simulate online status
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Animation or status update
            }
        }
    }

    // MARK: - Header

    private var conciergeHeader: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Concierge avatar
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [.cyan.opacity(0.5), .blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 50, height: 50)

                    Image(systemName: "person.badge.shield.checkmark")
                        .font(.title3)
                        .foregroundColor(.white)

                    // Online indicator
                    Circle()
                        .fill(Color.green)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(Color.black, lineWidth: 2)
                        )
                        .offset(x: 18, y: 18)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Premium Concierge")
                        .font(.headline)
                        .foregroundColor(.white)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("Online • Available 24/7")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                // Quick actions menu
                Menu {
                    Button(action: { showRequestForm = true }) {
                        Label("Submit Formal Request", systemImage: "doc.text")
                    }

                    Button(action: { /* View history */ }) {
                        Label("Request History", systemImage: "clock")
                    }

                    Button(action: { /* Call concierge */ }) {
                        Label("Call Concierge", systemImage: "phone")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundColor(.cyan)
                }
            }
            .padding()
            .background(
                Rectangle()
                    .fill(Color(.systemGray6).opacity(0.1))
            )

            // Service categories quick access
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    quickServiceButton(icon: "fork.knife", title: "Dining", color: .green)
                    quickServiceButton(icon: "airplane", title: "Travel", color: .purple)
                    quickServiceButton(icon: "ticket", title: "Events", color: .orange)
                    quickServiceButton(icon: "building.2", title: "Hotels", color: .cyan)
                    quickServiceButton(icon: "star", title: "Special", color: .yellow)
                }
                .padding()
            }
            .background(
                Rectangle()
                    .fill(Color.black)
            )

            Divider()
                .background(Color.gray.opacity(0.3))
        }
    }

    private func quickServiceButton(icon: String, title: String, color: Color) -> some View {
        Button(action: {
            messageText = "I need help with \(title.lowercased())"
        }) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(color.opacity(0.2))
                    )

                Text(title)
                    .font(.caption2)
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - Messages ScrollView

    private var messagesScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.conciergeMessages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }

                    if viewModel.isLoading {
                        HStack {
                            TypingIndicator()
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.conciergeMessages.count) { _, _ in
                if let lastMessage = viewModel.conciergeMessages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - Message Input

    private var messageInputArea: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.gray.opacity(0.3))

            HStack(spacing: 12) {
                // Attachment button
                Button(action: { /* Handle attachment */ }) {
                    Image(systemName: "paperclip")
                        .font(.title3)
                        .foregroundColor(.cyan)
                }

                // Text input
                HStack {
                    TextField("Type your message...", text: $messageText, axis: .vertical)
                        .foregroundColor(.white)
                        .focused($isInputFocused)
                        .lineLimit(1...5)

                    if !messageText.isEmpty {
                        Button(action: { messageText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemGray6).opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                        )
                )

                // Send button
                Button(action: sendMessage) {
                    Image(systemName: messageText.isEmpty ? "mic.fill" : "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            messageText.isEmpty ?
                            LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                        )
                }
                .disabled(messageText.isEmpty)
            }
            .padding()
            .background(
                Rectangle()
                    .fill(Color.black)
            )
        }
    }

    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        let message = messageText
        messageText = ""
        isInputFocused = false

        viewModel.sendConciergeMessage(message)
    }

    // MARK: - Formal Request Form

    private var formalRequestForm: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                Form {
                    Section {
                        Picker("Request Type", selection: $selectedRequestType) {
                            ForEach([SimpleConciergeRequest.RequestType.dining, .travel, .event, .general], id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.menu)
                    } header: {
                        Text("Request Type")
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))

                    Section {
                        Picker("Priority", selection: $selectedPriority) {
                            ForEach([SimpleConciergeRequest.Priority.low, .medium, .high, .urgent], id: \.self) { priority in
                                HStack {
                                    Circle()
                                        .fill(priorityColor(priority))
                                        .frame(width: 8, height: 8)
                                    Text(priority.rawValue)
                                }
                                .tag(priority)
                            }
                        }
                        .pickerStyle(.menu)
                    } header: {
                        Text("Priority Level")
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))

                    Section {
                        TextEditor(text: $requestDetails)
                            .frame(minHeight: 120)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                    } header: {
                        Text("Request Details")
                    } footer: {
                        Text("Please provide as much detail as possible about your request. Our concierge team will respond within 15 minutes.")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))

                    Section {
                        Button(action: submitFormalRequest) {
                            HStack {
                                Spacer()
                                Text("Submit Request")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                        .disabled(requestDetails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Formal Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showRequestForm = false
                    }
                    .foregroundColor(.cyan)
                }
            }
        }
    }

    private func submitFormalRequest() {
        let request = SimpleConciergeRequest(
            type: selectedRequestType,
            details: requestDetails,
            priority: selectedPriority
        )

        viewModel.submitConciergeRequest(request)

        // Reset form
        requestDetails = ""
        selectedRequestType = .general
        selectedPriority = .medium
        showRequestForm = false
    }

    private func priorityColor(_ priority: SimpleConciergeRequest.Priority) -> Color {
        switch priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
}

// MARK: - Supporting Views

struct MessageBubble: View {
    let message: ConciergeMessage

    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer()
            }

            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(message.isFromUser ? .black : .white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(message.isFromUser ?
                                  LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                  LinearGradient(colors: [Color(.systemGray6).opacity(0.3)], startPoint: .top, endPoint: .bottom)
                            )
                    )

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
            }
            .frame(maxWidth: 280, alignment: message.isFromUser ? .trailing : .leading)

            if !message.isFromUser {
                Spacer()
            }
        }
    }
}

struct TypingIndicator: View {
    @State private var animationOffset: CGFloat = 0

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.gray)
                    .frame(width: 8, height: 8)
                    .offset(y: animationOffset)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animationOffset
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.systemGray6).opacity(0.3))
        )
        .onAppear {
            animationOffset = -4
        }
    }
}

// MARK: - Suggested Responses

struct SuggestedResponsesView: View {
    let suggestions: [String]
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(suggestions, id: \.self) { suggestion in
                    Button(action: { onSelect(suggestion) }) {
                        Text(suggestion)
                            .font(.subheadline)
                            .foregroundColor(.cyan)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .stroke(Color.cyan, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    NavigationStack {
        ConciergeView()
    }
}
