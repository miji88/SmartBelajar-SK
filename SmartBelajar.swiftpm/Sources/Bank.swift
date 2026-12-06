import Foundation

// Build 2: exactly 200 deterministic questions per year/subject.
enum Bank {
    static func questions(_ year: Int, _ subject: String) -> [Question] {
        guard [2, 4, 6].contains(year) else { return [] }
        switch subject {
        case "Matematik": return (0..<200).map { BankMath.make(year, $0) }
        case "Sains": return (0..<200).map { BankScience.make(year, $0) }
        case "Bahasa Melayu": return (0..<200).map { BankMalay.make(year, $0) }
        case "Bahasa Inggeris", "English": return (0..<200).map { BankEnglish.make(year, $0) }
        default: return []
        }
    }

    static func create(_ year: Int, _ subject: String, _ index: Int, _ topic: String,
                       _ prompt: String, _ answer: String, _ distractors: [String],
                       _ explanation: String) -> Question {
        var options = [answer]
        for item in distractors where !item.isEmpty && !options.contains(item) {
            options.append(item)
            if options.count == 4 { break }
        }
        precondition(options.count == 4, "Invalid choices: \(subject) \(year) \(index)")
        return Question(id: "b2-\(year)-\(subject)-\(index)", topic: topic, prompt: prompt,
                        options: options.shuffled(), answer: answer, explanation: explanation)
    }

    static func number(_ year: Int, _ index: Int, _ topic: String, _ prompt: String,
                       _ answer: Int, _ explanation: String) -> Question {
        let alternatives = [answer + 1, answer + 10, answer - 1, answer + 2, answer + 5]
            .filter { $0 >= 0 && $0 != answer }.map(String.init)
        return create(year, "Matematik", index, topic, prompt, String(answer), alternatives, explanation)
    }

    // Each row is "prompt|answer|explanation"; other answers from the same topic
    // form plausible distractors. Repeated answers are removed before selection.
    static func fact(_ year: Int, _ subject: String, _ index: Int, _ topic: String,
                     _ rows: [String]) -> Question {
        precondition(rows.count == 25, "Each topic must have 25 questions: \(topic)")
        let parts = rows[index % 25].components(separatedBy: "|")
        precondition(parts.count == 3 && parts.allSatisfy { !$0.isEmpty })
        let answer = parts[1]
        var alternatives: [String] = []
        for offset in 1..<25 {
            let candidate = rows[(index % 25 + offset) % 25].components(separatedBy: "|")[1]
            if candidate != answer && !alternatives.contains(candidate) {
                alternatives.append(candidate)
            }
            if alternatives.count == 3 { break }
        }
        precondition(alternatives.count == 3, "Not enough distinct answers in \(topic)")
        return create(year, subject, index, topic, parts[0], answer, alternatives, parts[2])
    }
}
