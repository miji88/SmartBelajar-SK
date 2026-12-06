import SwiftUI
import PencilKit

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
private struct ChoiceTile: View {
    let title: String
    let icon: String
    let selected: Bool

    var body: some View {
        Label(title, systemImage: icon)
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 8)
            .background(selected ? Color.indigo.opacity(0.13) : Color.secondary.opacity(0.07),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(selected ? Color.indigo : Color.secondary.opacity(0.22), lineWidth: selected ? 2 : 1)
            }
    }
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
    let subjects = ["Matematik", "Sains", "Bahasa Melayu", "Bahasa Inggeris"]
    var results: [Result] { (try? JSONDecoder().decode([Result].self, from: stored)) ?? [] }
    var bank: [Question] { Bank.questions(year, subject) }
    var topics: [String] { ["Semua"] + Array(Set(bank.map(\.topic))).sorted() }
    var available: [Question] { bank.filter { topic == "Semua" || $0.topic == topic } }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Smart Belajar SK")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                        Text("Belajar • Berlatih • Berjaya").font(.subheadline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(
                        LinearGradient(colors: [Color(red: 0.12, green: 0.18, blue: 0.35), .indigo],
                                       startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 16)
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pilih profil").font(.subheadline.weight(.semibold))
                        HStack(spacing: 8) {
                            ForEach([2, 4, 6], id: \.self) { value in
                                Button {
                                    year = value
                                    topic = "Semua"
                                } label: {
                                    ChoiceTile(title: "Tahun \(value)", icon: "person.crop.circle", selected: year == value)
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(year == value ? .isSelected : [])
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pilih subjek").font(.subheadline.weight(.semibold))
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(subjects, id: \.self) { value in
                                Button {
                                    subject = value
                                    topic = "Semua"
                                } label: {
                                    ChoiceTile(title: value, icon: subjectIcon(value), selected: subject == value)
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(subject == value ? .isSelected : [])
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        LabeledContent("Topik") {
                            Picker("Topik", selection: $topic) {
                                ForEach(topics, id: \.self) { Text($0).tag($0) }
                            }
                            .labelsHidden()
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Bilangan soalan").font(.subheadline.weight(.semibold))
                            Picker("Bilangan soalan", selection: $count) {
                                ForEach([5, 10, 20, 30], id: \.self) { Text("\($0)").tag($0) }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                        Divider()
                        Toggle("Mod ujian (jawapan selepas tamat)", isOn: $exam)
                    }
                    .font(.subheadline)
                    .padding(14)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))

                    VStack(spacing: 8) {
                        Text("\(available.count) soalan tersedia • Sesi: \(min(count, available.count)) soalan")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button {
                            session = Array(available.shuffled().prefix(count))
                            playing = true
                        } label: {
                            Label("Mula latihan", systemImage: "play.fill")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 32)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(available.isEmpty)
                        Button {
                            history = true
                        } label: {
                            Label("Rekod prestasi", systemImage: "chart.bar.xaxis")
                                .font(.subheadline.weight(.medium))
                                .frame(maxWidth: .infinity, minHeight: 32)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(20)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }.navigationTitle("Pembelajaran")
            .navigationBarTitleDisplayMode(.inline)
            .tint(.indigo)
            .sheet(isPresented: $playing) { Quiz(questions: session, year: year, subject: subject, exam: exam) { result in var all = results; all.append(result); if let data = try? JSONEncoder().encode(all) { stored = data } } }
            .sheet(isPresented: $history) { History(results: results) }
        }
    }
    private func subjectIcon(_ value: String) -> String {
        switch value {
        case "Matematik": return "function"
        case "Sains": return "leaf"
        case "Bahasa Melayu": return "book"
        default: return "text.bubble"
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
                VStack(alignment: .leading, spacing: 14) {
                    if finished {
                        Text("Tahniah! \(score)/\(questions.count)").font(.system(.title2, design: .rounded).weight(.bold))
                        Text("\(score * 100 / max(1, questions.count))% betul").font(.subheadline.weight(.semibold))
                        ForEach(Array(questions.enumerated()), id: \.offset) { i,q in
                            VStack(alignment: .leading, spacing: 8) { Text(q.prompt).font(.headline); Text("Jawapan anda: \(answers[i])").foregroundStyle(answers[i] == q.answer ? Color.green : Color.red); Text("Jawapan betul: \(q.answer)"); Text(q.explanation).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding().background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }
                        Button("Kembali ke menu") { dismiss() }.buttonStyle(.borderedProminent)
                    } else if !questions.isEmpty {
                        let q = questions[index]
                        ProgressView(value: Double(index + 1), total: Double(questions.count))
                        Text("Soalan \(index+1) / \(questions.count) • \(q.topic)").font(.footnote).foregroundStyle(.secondary)
                        Text(q.prompt).font(.headline).fixedSize(horizontal: false, vertical: true)
                        ForEach(q.options, id: \.self) { option in
                            Button { selected = option } label: {
                                HStack { Text(option).font(.subheadline); Spacer(minLength: 12); if checked && option == q.answer { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) } else if selected == option { Image(systemName: "largecircle.fill.circle").foregroundStyle(Color.indigo) } else { Image(systemName: "circle").foregroundStyle(.secondary) } }.padding(.horizontal, 14).padding(.vertical, 8).frame(maxWidth: .infinity, minHeight: 48).background(selected == option ? Color.indigo.opacity(0.13) : Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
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
                }.font(.subheadline).padding(20).frame(maxWidth: 680).frame(maxWidth: .infinity)
            }.navigationTitle("Tahun \(year) • \(subject)").navigationBarTitleDisplayMode(.inline).tint(.indigo).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Keluar") { if finished { dismiss() } else { confirmExit = true } } } }.confirmationDialog("Keluar tanpa menyimpan sesi?", isPresented: $confirmExit) { Button("Keluar", role: .destructive) { dismiss() } }.interactiveDismissDisabled(!finished)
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
            }.font(.subheadline).navigationTitle("Rekod prestasi").navigationBarTitleDisplayMode(.inline).tint(.indigo).toolbar { Button("Tutup") { dismiss() } }
        }
    }
}
