import SwiftUI
import PencilKit

struct Question: Identifiable {
    let id: String
    let topic: String
    let prompt: String
    let options: [String]
    let answer: String
    let explanation: String
}
struct Result: Codable, Identifiable {
    var id = UUID()
    let year: Int
    let subject: String
    let score: Int
    let total: Int
    let date: Date
    let missed: [String]
}
@main struct SmartBelajarApp: App {
    var body: some Scene { WindowGroup { Home() } }
}
struct Home: View {
    @AppStorage("results") private var stored = Data()
    @State private var year = 2
    @State private var subject = "Matematik"
    @State private var count = 10
    @State private var exam = false
    @State private var session: [Question] = []
    @State private var playing = false
    @State private var history = false
    @State private var topic = "Semua"
    let subjects = ["Matematik", "Sains", "Bahasa Melayu", "English"]
    var results: [Result] { (try? JSONDecoder().decode([Result].self, from: stored)) ?? [] }
    var bank: [Question] { Bank.questions(year, subject) }
    var topics: [String] { ["Semua"] + Array(Set(bank.map(\.topic))).sorted() }
    var available: [Question] { bank.filter { topic == "Semua" || $0.topic == topic } }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading) {
                        Text("Smart Belajar SK").font(.largeTitle.bold())
                        Text("Belajar • Berlatih • Berjaya").font(.title3)
                    }.foregroundStyle(.white).frame(maxWidth: .infinity, alignment: .leading).padding(28).background(Color.indigo, in: RoundedRectangle(cornerRadius: 24))
                    Text("Pilih profil").font(.title2.bold())
                    HStack {
                        ForEach([2,4,6], id: \.self) { y in
                            Button { year = y; topic = "Semua" } label: {
                                VStack(spacing: 12) { Text(y == 2 ? "🚀" : y == 4 ? "🌟" : "🏆").font(.largeTitle); Text("Tahun \(y)").font(.title2.bold()) }.frame(maxWidth: .infinity).padding(20).background(year == y ? Color.indigo.opacity(0.18) : Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                            }.buttonStyle(.plain).accessibilityAddTraits(year == y ? .isSelected : [])
                        }
                    }
                    Text("Pilih subjek").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.flexible()),GridItem(.flexible())], spacing: 12) {
                        ForEach(subjects, id: \.self) { s in
                            Button { subject = s; topic = "Semua" } label: {
                                Label(s, systemImage: s == "Matematik" ? "function" : s == "Sains" ? "leaf" : "book").font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 70).background(subject == s ? Color.blue.opacity(0.18) : Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                            }.buttonStyle(.plain).accessibilityAddTraits(subject == s ? .isSelected : [])
                        }
                    }
                    Picker("Topik", selection: $topic) { ForEach(topics, id: \.self) { Text($0).tag($0) } }
                    Picker("Bilangan soalan", selection: $count) { ForEach([5,10,20,30], id: \.self) { Text("\($0)").tag($0) } }.pickerStyle(.segmented)
                    Toggle("Mod ujian (jawapan selepas tamat)", isOn: $exam)
                    Text("\(available.count) soalan tersedia • Sesi: \(min(count, available.count)) soalan").foregroundStyle(.secondary)
                    Button { session = Array(available.shuffled().prefix(count)); playing = true } label: { Text("Mula latihan").font(.title2.bold()).frame(maxWidth: .infinity).padding(12) }.buttonStyle(.borderedProminent).disabled(available.isEmpty)
                    Button { history = true } label: { Label("Rekod prestasi", systemImage: "chart.bar.xaxis").frame(maxWidth: .infinity) }.buttonStyle(.bordered)
                }.padding(24).frame(maxWidth: 950)
            }.navigationTitle("Pembelajaran")
            .sheet(isPresented: $playing) { Quiz(questions: session, year: year, subject: subject, exam: exam) { result in var all = results; all.append(result); if let data = try? JSONEncoder().encode(all) { stored = data } } }
            .sheet(isPresented: $history) { History(results: results) }
        }
    }
}
struct Scratch: UIViewRepresentable {
    func makeUIView(context: Context) -> PKCanvasView { let v = PKCanvasView(); v.drawingPolicy = .anyInput; v.tool = PKInkingTool(.pen, color: .label, width: 4); v.backgroundColor = .secondarySystemBackground; return v }
    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}
struct Quiz: View {
    let questions: [Question]; let year: Int; let subject: String; let exam: Bool; let save: (Result) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var index = 0
    @State private var selected: String? = nil
    @State private var checked = false
    @State private var answers: [String] = []
    @State private var finished = false
    @State private var scratch = false
    @State private var confirmExit = false
    var score: Int { zip(questions, answers).filter { $0.0.answer == $0.1 }.count }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if finished {
                        Text("Tahniah! \(score)/\(questions.count)").font(.largeTitle.bold())
                        Text("\(score * 100 / max(1, questions.count))% betul").font(.title)
                        ForEach(Array(questions.enumerated()), id: \.offset) { i,q in
                            VStack(alignment: .leading, spacing: 8) { Text(q.prompt).font(.headline); Text("Jawapan anda: \(answers[i])").foregroundStyle(answers[i] == q.answer ? Color.green : Color.red); Text("Jawapan betul: \(q.answer)"); Text(q.explanation).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding().background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }
                        Button("Kembali ke menu") { dismiss() }.buttonStyle(.borderedProminent)
                    } else if !questions.isEmpty {
                        let q = questions[index]
                        ProgressView(value: Double(index + 1), total: Double(questions.count))
                        Text("Soalan \(index+1) / \(questions.count) • \(q.topic)").foregroundStyle(.secondary)
                        Text(q.prompt).font(.title.bold())
                        ForEach(q.options, id: \.self) { option in
                            Button { selected = option } label: {
                                HStack { Text(option).font(.title3); Spacer(); if checked && option == q.answer { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) } else if selected == option { Image(systemName: "largecircle.fill.circle") } }.padding(18).frame(maxWidth: .infinity).background(selected == option ? Color.blue.opacity(0.18) : Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                            }.buttonStyle(.plain).disabled(checked)
                        }
                        if subject == "Matematik" { Toggle("Ruang kiraan Apple Pencil / jari", isOn: $scratch); if scratch { Scratch().id(index).frame(height: 200).clipShape(RoundedRectangle(cornerRadius: 12)) } }
                        if checked && !exam { Text(selected == q.answer ? "Betul!" : "Jawapan betul: \(q.answer)").font(.headline); Text(q.explanation) }
                        Button(checked || exam ? (index == questions.count-1 ? "Tamat" : "Seterusnya") : "Semak jawapan") {
                            guard let selected else { return }
                            if !checked && !exam { checked = true; return }
                            answers.append(selected)
                            if index == questions.count-1 { finished = true; let missed = zip(questions, answers).filter { $0.0.answer != $0.1 }.map { $0.0.topic }; save(Result(year: year, subject: subject, score: score, total: questions.count, date: Date(), missed: missed)) } else { index += 1; self.selected = nil; checked = false }
                        }.buttonStyle(.borderedProminent).disabled(selected == nil).controlSize(.large)
                    }
                }.padding(24).frame(maxWidth: 850)
            }.navigationTitle("Tahun \(year) • \(subject)").toolbar { ToolbarItem(placement: .cancellationAction) { Button("Keluar") { if finished { dismiss() } else { confirmExit = true } } } }.confirmationDialog("Keluar tanpa menyimpan sesi?", isPresented: $confirmExit) { Button("Keluar", role: .destructive) { dismiss() } }.interactiveDismissDisabled(!finished)
        }
    }
}
struct History: View {
    let results: [Result]
    @Environment(\.dismiss) var dismiss
    @State private var year = 2
    var body: some View {
        NavigationStack {
            List {
                Picker("Profil", selection: $year) { ForEach([2,4,6], id: \.self) { Text("Tahun \($0)").tag($0) } }.pickerStyle(.segmented)
                let rows = results.filter { $0.year == year }
                let total = rows.reduce(0) { $0 + $1.total }
                let correct = rows.reduce(0) { $0 + $1.score }
                Section("Ringkasan") { Text("Soalan dijawab: \(total)"); Text("Ketepatan: \(total == 0 ? 0 : correct * 100 / total)%") }
                Section("Topik untuk ulang kaji") { let grouped = Dictionary(grouping: rows.flatMap(\.missed), by: { $0 }); if grouped.isEmpty { Text("Tiada rekod kesalahan") }; ForEach(grouped.keys.sorted(), id: \.self) { key in Text("\(key): \(grouped[key]?.count ?? 0) kesalahan") } }
                Section("Sejarah latihan") { ForEach(rows.reversed()) { r in VStack(alignment: .leading) { Text("\(r.subject) — \(r.score)/\(r.total)"); Text(r.date.formatted()).font(.caption).foregroundStyle(.secondary) } } }
            }.navigationTitle("Rekod prestasi").toolbar { Button("Tutup") { dismiss() } }
        }
    }
}
