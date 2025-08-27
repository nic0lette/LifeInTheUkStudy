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
            if currentLineIndex > 0 {
                currentLineIndex -= 1
            } else {
                currentLineIndex = lines.count - 1
            }
            speakCurrentLine()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            currentLineIndex = (currentLineIndex + 1) % lines.count
            speakCurrentLine()
            return .handled
        }
    }

    func loadSpeakText() {
        if let filepath = Bundle.main.path(forResource: "speak", ofType: "txt") {
            do {
                let contents = try String(contentsOfFile: filepath, encoding: .utf8)
                self.lines = contents.components(separatedBy: .newlines).filter { !$0.isEmpty }
                speakCurrentLine()
            } catch {
                print("Error loading speak.txt: \(error)")
                self.lines = ["Error loading questions."]
            }
        } else {
            print("speak.txt not found.")
            self.lines = ["speak.txt not found."]
        }
    }

    func speakCurrentLine() {
        guard currentLineIndex < lines.count else { return }
        let utterance = AVSpeechUtterance(string: lines[currentLineIndex])
        utterance.voice = AVSpeechSynthesisVoice(identifier: "Fiona (Enhanced)")
        utterance.rate = 0.65
        speechSynthesizer.stopSpeaking(at: .word) // Stop any ongoing speech
        speechSynthesizer.speak(utterance)
    }
}

#Preview {
    ContentView()
}
