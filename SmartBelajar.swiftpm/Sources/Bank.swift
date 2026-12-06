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
}
