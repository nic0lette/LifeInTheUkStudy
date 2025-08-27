//
//  ContentView.swift
//  Life in the UK Study
//
//  Created by Nikki Borrelli on 27/08/2025.
//

import SwiftUI
import AVFoundation // Import AVFoundation for speech synthesis

struct ContentView: View {
    @State private var lines: [String] = []
    @State private var currentLineIndex: Int = 0
    @FocusState private var isFocused: Bool // Add FocusState
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var writableSpeakFilePath: URL? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        return documentsDirectory.appendingPathComponent("speak.txt")
    }

    var body: some View {
        VStack {
            Text("Question \(currentLineIndex + 1)")
                .font(.headline)
                .padding(.bottom, 10)

            Text(currentLineIndex < lines.count ? lines[currentLineIndex] : "Loading...")
                .font(.title)
                .multilineTextAlignment(.center)
                .padding()
                .accessibility(label: Text(currentLineIndex < lines.count ? lines[currentLineIndex] : "Loading..."))
        }
        .padding()
        .onAppear {
            loadSpeakText()
            isFocused = true // Request focus on appear
        }
        .focusable() // Make the VStack focusable
        .focused($isFocused) // Bind focus state
        .onKeyPress(.leftArrow) {
            navigateQuestions(direction: .previous)
            return .handled
        }
        .onKeyPress(.rightArrow) {
            navigateQuestions(direction: .next)
            return .handled
        }
        .onKeyPress("s") {
            markCurrentQuestionAsSkipped()
            return .handled
        }
    }

    enum NavigationDirection {
        case next
        case previous
    }

    func navigateQuestions(direction: NavigationDirection) {
        var newIndex = currentLineIndex
        var found = false

        repeat {
            if direction == .next {
                newIndex = (newIndex + 1) % lines.count
            } else {
                newIndex = (newIndex - 1 + lines.count) % lines.count
            }

            if !lines[newIndex].starts(with: "!Skip") {
                found = true
            }
            // Prevent infinite loop if all questions are skipped
            if newIndex == currentLineIndex && !found {
                break
            }
        } while !found

        currentLineIndex = newIndex
        speakCurrentLine()
    }

    func loadSpeakText() {
        guard let writablePath = writableSpeakFilePath else {
            print("Could not determine writable speak.txt path.")
            self.lines = ["Error loading questions."]
            return
        }

        let fileManager = FileManager.default

        // Check if the writable speak.txt exists in Documents directory
        if !fileManager.fileExists(atPath: writablePath.path) {
            // If not, copy it from the app bundle
            if let bundlePath = Bundle.main.path(forResource: "speak", ofType: "txt") {
                do {
                    try fileManager.copyItem(atPath: bundlePath, toPath: writablePath.path)
                    print("Copied speak.txt from bundle to Documents directory.")
                } catch {
                    print("Error copying speak.txt from bundle: \(error)")
                    self.lines = ["Error loading questions."]
                    return
                }
            } else {
                print("speak.txt not found in app bundle.")
                self.lines = ["speak.txt not found."]
                return
            }
        }

        // Now load from the writable path
        do {
            let contents = try String(contentsOf: writablePath, encoding: .utf8)
            self.lines = contents.components(separatedBy: .newlines).filter { !$0.isEmpty }
            navigateQuestions(direction: .next)
        } catch {
            print("Error loading speak.txt from writable path \(writablePath.path): \(error)")
            self.lines = ["Error loading questions."]
        }
    }

    func speakCurrentLine() {
        guard currentLineIndex < lines.count else { return }
        let utterance = AVSpeechUtterance(string: lines[currentLineIndex])
        utterance.voice = AVSpeechSynthesisVoice(identifier: "Fiona (Enhanced)")
        utterance.rate = 0.7
        speechSynthesizer.stopSpeaking(at: .word) // Stop any ongoing speech
        speechSynthesizer.speak(utterance)
    }

    func markCurrentQuestionAsSkipped() {
        guard currentLineIndex < lines.count, let filepath = writableSpeakFilePath else { return }

        var updatedLines = lines
        let currentLine = updatedLines[currentLineIndex]

        if !currentLine.starts(with: "!Skip") {
            updatedLines[currentLineIndex] = "!Skip " + currentLine
            do {
                let newContents = updatedLines.joined(separator: "\n")
                try newContents.write(to: filepath, atomically: true, encoding: .utf8)
                self.lines = updatedLines // Update the in-memory lines
                print("Question \(currentLineIndex + 1) marked as skipped.")
                // Automatically move to the next question after skipping
                navigateQuestions(direction: .next)
            } catch {
                print("Error writing to speak.txt at \(filepath.path): \(error)")
            }
        } else {
            print("Question \(currentLineIndex + 1) is already skipped.")
        }
    }
}

#Preview {
    ContentView()
}
