import CoreGraphics
import Foundation

struct Picture: Codable, Identifiable, Equatable {
  let id: UUID
  var top = 0.0
  var bottom = 0.0
  // A single capture can supply several independently editable regions.
  // Optional keys also keep existing v1 JPEGs readable.
  var sourceID: UUID?
  var left: Double?
  var right: Double?
  var width: Int?
  var height: Int?
  var url: URL {
    Settings.folder.appendingPathComponent(
      sourceID.map { $0.uuidString + ".png" } ?? id.uuidString + ".jpg")
  }

  func cropRect(width: Int, height: Int) -> CGRect {
    let w = CGFloat(width)
    let h = CGFloat(height)
    let x = (w * (left ?? 0)).rounded()
    let y = (h * top).rounded()
    return CGRect(
      x: x, y: y, width: (w * (1 - (right ?? 0))).rounded() - x,
      height: (h * (1 - bottom)).rounded() - y
    )
    .intersection(CGRect(x: 0, y: 0, width: w, height: h))
  }

  var pixelRect: CGRect? {
    guard let width, let height else { return nil }
    let rect = cropRect(width: width, height: height)
    return rect.isEmpty ? nil : rect
  }
}

struct ResultGroup: Identifiable, Codable, Equatable {
  var id = UUID()
  var keywords = ""
  var pictures: [Picture] = []
  // Insert the live, labelled PayPay row between the static screenshots.
  var rowIndex = 0
  var payPay: [Picture]?

  static let defaults = "PayPay, PayPay銀行, PayPay Bank, ペイペイ銀行, ぺいぺいぎんこう"
  var suggestions: [String] {
    keywords.components(separatedBy: CharacterSet(charactersIn: ",、\n"))
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
      .filter { !$0.isEmpty }
  }

  static func key(_ value: String) -> String {
    value.folding(
      options: [.widthInsensitive, .caseInsensitive, .diacriticInsensitive],
      locale: Locale(identifier: "ja_JP")
    )
    .applyingTransform(.hiraganaToKatakana, reverse: false)?
    .filter { !$0.isWhitespace } ?? value
  }
}

struct Settings: Codable, Equatable {
  var avatar: Picture?
  var home: [Picture] = []  // Legacy banners
  var recommended: [Picture]?
  var categories: [Picture]?
  var usesSections: Bool {
    !(recommended ?? []).isEmpty || !(categories ?? []).isEmpty
  }
  var details: [Picture] = []
  var groups = [ResultGroup(keywords: ResultGroup.defaults)]
  var searchDelay = 520
  var homeDelay = 320
  var description = "PayPay銀行の残高照会、入出金明細、振込を体験できます。実際の取引は行われません。"
  var instructions = "「Mở」をタップすると、練習用のPayPay銀行アプリが開きます。"

  func suggestions(for text: String) -> [String] {
    let key = ResultGroup.key(text)
    var seen = Set<String>()
    return groups.flatMap(\.suggestions).filter {
      let label = ResultGroup.key($0)
      return (key.isEmpty || label.hasPrefix(key)) && seen.insert(label).inserted
    }
  }

  func result(for text: String) -> ResultGroup? {
    let key = ResultGroup.key(text)
    guard !key.isEmpty else { return nil }
    // Prefer an exact alias, then the longest configured prefix.
    let aliases = groups.flatMap { group in
      group.suggestions.map { (ResultGroup.key($0), group) }
    }
    if let best = aliases.filter({ !$0.0.isEmpty && key.hasPrefix($0.0) })
      .max(by: { $0.0.count < $1.0.count })
    {
      return best.1
    }
    return aliases.first(where: { $0.0.hasPrefix(key) })?.1
  }

  static let folder = URL.applicationSupportDirectory.appendingPathComponent("StoreDemo")
  static let file = folder.appendingPathComponent("settings-v1.json")

  static func load() throws -> Settings {
    guard FileManager.default.fileExists(atPath: file.path) else { return Settings() }
    var saved = try JSONDecoder().decode(Settings.self, from: Data(contentsOf: file))
    // Older installs persisted the sample copy alongside user edits. Only replace exact defaults.
    let defaults = Settings()
    if saved.description == "PayPay銀行 デモの残高照会、入出金明細、振込を体験できます。実際の取引は行われません。" {
      saved.description = defaults.description
    }
    if saved.instructions == "「Mở」をタップすると、この端末の PayPay銀行 デモ が開きます。" {
      saved.instructions = defaults.instructions
    }
    let oldKeywords = "PayPay, PayPay銀行, PayPay Bank, PayPay銀行 デモ, ペイペイ銀行, ぺいぺいぎんこう"
    for index in saved.groups.indices where saved.groups[index].keywords == oldKeywords {
      saved.groups[index].keywords = ResultGroup.defaults
    }
    return saved
  }

  static func prepareFolder() throws {
    var url = folder
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    var options = URLResourceValues()
    options.isExcludedFromBackup = true
    try url.setResourceValues(options)
  }

  func save() throws {
    try Self.prepareFolder()
    try JSONEncoder().encode(self).write(to: Self.file, options: .atomic)
  }

  var keywordError: String? {
    var aliases = Set<String>()
    for group in groups {
      let keys = Set(group.suggestions.map(ResultGroup.key))
      guard !keys.isEmpty else { return "Mỗi cụm kết quả cần ít nhất một từ khóa." }
      guard aliases.isDisjoint(with: keys) else {
        return "Một từ khóa đang nằm trong nhiều cụm. Hãy giữ mỗi từ khóa trong một cụm."
      }
      aliases.formUnion(keys)
    }
    return aliases.contains("paypay") ? nil : "Hãy giữ từ khóa PayPay trong một cụm kết quả."
  }

  private var imageFiles: Set<String> {
    let pictures = home + details + groups.flatMap(\.pictures) + [avatar].compactMap { $0 }
    let sections = (recommended ?? []) + (categories ?? []) + groups.flatMap { $0.payPay ?? [] }
    return Set((pictures + sections).map { $0.url.lastPathComponent })
  }

  // An unfinished configuration may still own an avatar or legacy image.
  func discardUnusedImages(keeping draft: Settings? = nil) {
    let used = imageFiles.union(draft?.imageFiles ?? [])
    let files = try? FileManager.default.contentsOfDirectory(
      at: Self.folder, includingPropertiesForKeys: nil)
    for file in files ?? []
    where ["jpg", "png"].contains(file.pathExtension) && !used.contains(file.lastPathComponent) {
      try? FileManager.default.removeItem(at: file)
    }
  }
}
