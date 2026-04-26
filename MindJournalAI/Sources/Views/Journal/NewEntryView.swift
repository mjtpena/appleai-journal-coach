import SwiftUI

struct NewEntryView: View {
    @StateObject private var vm = JournalEntryViewModel(context: PersistenceController.shared.container.viewContext)
    @StateObject private var speech = SpeechService()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $vm.content)
                    .font(.body)
                    .padding()
                    .overlay(alignment: .topLeading) {
                        if vm.content.isEmpty {
                            Text("Write freely — no rules here...")
                                .foregroundStyle(.secondary)
                                .padding(20)
                                .allowsHitTesting(false)
                        }
                    }

                Divider()

                HStack(spacing: 16) {
                    ForEach(MoodScore.allCases, id: \.self) { m in
                        Button(m.emoji) { vm.moodScore = m }
                            .font(.title2)
                            .padding(8)
                            .background(vm.moodScore == m ? m.color.opacity(0.2) : Color.clear)
                            .cornerRadius(8)
                    }
                    Spacer()
                    Button {
                        if speech.isRecording {
                            vm.content += speech.stopRecording()
                        } else {
                            speech.startRecording()
                        }
                    } label: {
                        Image(systemName: speech.isRecording ? "stop.circle.fill" : "mic.fill")
                            .font(.title2)
                            .foregroundStyle(speech.isRecording ? .red : Color(hex: "FF6B6B"))
                    }
                }
                .padding()

                if let r = vm.aiResponse {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Mia's Response", systemImage: "sparkles")
                                .font(.caption.bold()).foregroundStyle(Color(hex: "FF6B6B"))
                            Text(r).font(.body)
                        }
                        .padding().background(Color(hex: "FFF8F0")).cornerRadius(12)
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 160)
                }

                Button(vm.isLoading ? "Mia is thinking..." : "Submit & Get Response") {
                    Task { await vm.submitEntry() }
                }
                .font(.headline).foregroundStyle(.white)
                .frame(maxWidth: .infinity).padding()
                .background(vm.canSubmit ? Color(hex: "FF6B6B") : Color.gray)
                .cornerRadius(14)
                .disabled(!vm.canSubmit || vm.isLoading)
                .padding()
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
