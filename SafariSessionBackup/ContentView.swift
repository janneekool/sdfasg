import SwiftUI
import UIKit

struct ContentView: View {
    @State private var status = "Нажмите «Проверить путь»."
    @State private var foundPath: String?
    @State private var exportURL: URL?
    @State private var showingShare = false

    // Candidate system location for Safari on iOS. The app must have
    // sufficient filesystem privileges for this read to succeed.
    private let safariCookiePath = "/var/mobile/Library/Cookies/Cookies.binarycookies"

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Safari Session Backup")
                    .font(.largeTitle.bold())

                Text("Диагностическая сборка: проверка доступа и экспорт исходного BinaryCookies-файла.")
                    .foregroundColor(.secondary)

                Group {
                    Text("Путь проверки:")
                        .font(.headline)
                    Text(safariCookiePath)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                }

                Button(action: checkFile) {
                    Label("Проверить путь", systemImage: "doc.text.magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button(action: exportFile) {
                    Label("Экспортировать BinaryCookies", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(foundPath == nil)

                Text(status)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                Text("Файл cookies содержит действующие данные авторизации. Не отправляйте его третьим лицам и не загружайте в публичные облачные хранилища.")
                    .font(.caption)
                    .foregroundColor(.red)
            }
            .padding()
            .navigationBarTitle("Диагностика", displayMode: .inline)
        }
        .sheet(isPresented: $showingShare, onDismiss: { exportURL = nil }) {
            if let url = exportURL {
                ActivityView(activityItems: [url])
            }
        }
    }

    private func checkFile() {
        let fm = FileManager.default
        guard fm.fileExists(atPath: safariCookiePath) else {
            foundPath = nil
            status = "Файл по этому пути не найден или недоступен. Это ещё не доказывает отсутствие cookies: путь может отличаться, либо приложению не хватает прав."
            return
        }

        do {
            let attrs = try fm.attributesOfItem(atPath: safariCookiePath)
            let size = (attrs[.size] as? NSNumber)?.intValue ?? 0
            // Attempt an actual read; fileExists alone does not prove access.
            _ = try Data(contentsOf: URL(fileURLWithPath: safariCookiePath), options: [.mappedIfSafe])
            foundPath = safariCookiePath
            status = "Файл найден и читается. Размер: \(size) байт. Можно экспортировать исходный файл."
        } catch {
            foundPath = nil
            status = "Файл найден, но чтение не удалось: \(error.localizedDescription)"
        }
    }

    private func exportFile() {
        guard let path = foundPath else { return }
        do {
            let source = URL(fileURLWithPath: path)
            let destination = FileManager.default.temporaryDirectory
                .appendingPathComponent("Safari-Cookies-Backup.binarycookies")
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: source, to: destination)
            exportURL = destination
            showingShare = true
            status = "Создана временная копия для экспорта. Сохраните её в локальное хранилище Windows через выбранный способ передачи."
        } catch {
            status = "Ошибка экспорта: \(error.localizedDescription)"
        }
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
