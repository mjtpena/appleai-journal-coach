import SwiftUI
import UIKit

struct NewEntryView: View {
    @StateObject private var vm = JournalEntryViewModel(context: PersistenceController.shared.container.viewContext)
    @StateObject private var speech = SpeechService()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TextEditor(text: $vm.content)
                    .font(.system(.body, design: .serif))
                    .padding()
                    .scrollDismissesKeyboard(.interactively)
                    .overlay(alignment: .topLeading) {
                        if vm.content.isEmpty {
                            Text("Write freely — no rules here...")
                                .foregroundStyle(.secondary)
                                .font(.system(.body, design: .serif))
                                .padding(20)
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel("Journal entry text")

                Divider()

                // Mood picker
                HStack(spacing: 8) {
                    ForEach(MoodScore.allCases, id: \.self) { m in
                        Button {
                            vm.moodScore = m
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            VStack(spacing: 2) {
                                Text(m.emoji)
                                    .font(.title2)
                                Text(m.label)
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundStyle(vm.moodScore == m ? m.color : .secondary)
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .padding(.vertical, 4)
                            .background(vm.moodScore == m ? m.color.opacity(0.2) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .accessibilityLabel("Mood: \(m.label)")
                        .accessibilityAddTraits(vm.moodScore == m ? .isSelected : [])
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
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(speech.isRecording ? "Stop recording" : "Start voice recording")
                }
                .padding(.horizontal)
                .padding(.vertical, 8)

                // Mia's response card
                if let r = vm.aiResponse {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Mia's Response", systemImage: "sparkles")
                                .font(.caption.bold()).foregroundStyle(Color(hex: "FF6B6B"))
                            Text(r).font(.body)
                        }
                        .padding()
                        .background(Color(hex: "FFF8F0"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 160)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Error display
                if let err = vm.error {
                    HStack {
                        Image(systemName: "exclamationmark.circle")
                        Text(err).font(.caption)
                    }
                    .foregroundStyle(.red)
                    .padding(.horizontal)
                    .padding(.bottom, 4)
                }

                Button(vm.isLoading ? "Mia is thinking..." : "Submit & Get Response") {
                    Task { await vm.submitEntry() }
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(vm.canSubmit ? Color(hex: "FF6B6B") : Color.gray)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .disabled(!vm.canSubmit || vm.isLoading)
                .padding()
                .accessibilityLabel(vm.isLoading ? "Mia is thinking" : "Submit entry and get Mia's response")
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: vm.aiResponse)
        }
    }
}
