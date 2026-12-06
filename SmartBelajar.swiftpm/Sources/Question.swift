struct Question: Identifiable {
    let id: String
    let topic: String
    let prompt: String
    let options: [String]
    let answer: String
    let explanation: String
}
