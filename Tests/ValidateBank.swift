import Foundation

@main
enum ValidateBank {
    static func main() {
        let subjects = ["Matematik", "Sains", "Bahasa Melayu", "Bahasa Inggeris"]
        var ids = Set<String>()
        var prompts = Set<String>()
        var total = 0
        var errors: [String] = []
        for year in [2,4,6] {
            for subject in subjects {
                let questions = Bank.questions(year, subject)
                if questions.count != 200 { errors.append("\(year) \(subject): \(questions.count) instead of 200") }
                var localPrompts = Set<String>()
                for q in questions {
                    total += 1
                    if q.id.isEmpty || !ids.insert(q.id).inserted { errors.append("Repeated/empty ID: \(q.id)") }
                    let normalized = q.prompt.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier:"ms_MY")).trimmingCharacters(in:.whitespacesAndNewlines)
                    if normalized.isEmpty || !prompts.insert(normalized).inserted { errors.append("Repeated/empty prompt: \(q.prompt)") }
                    if !localPrompts.insert(normalized).inserted { errors.append("Repeated within group: \(q.prompt)") }
                    if q.options.count != 4 || Set(q.options).count != 4 { errors.append("Options invalid: \(q.id)") }
                    if q.options.filter({ $0 == q.answer }).count != 1 { errors.append("Answer invalid: \(q.id)") }
                    if q.topic.isEmpty || q.explanation.count < 8 { errors.append("Metadata invalid: \(q.id)") }
                }
                print("Tahun \(year), \(subject): \(questions.count)")
            }
        }
        if total != 2400 { errors.append("Expected 2400, found \(total)") }
        if !errors.isEmpty {
            for e in errors.prefix(40) { fputs("ERROR: \(e)\n", stderr) }
            fputs("\(errors.count) validation errors\n", stderr)
            exit(1)
        }
        print("PASS: 2400 questions, 2400 unique prompt strings and IDs, 4 distinct choices, correct option once each.")
    }
}
