import AppIntents
import PhotosUI
import SwiftUI
import Vision

enum Slice: String, CaseIterable, Identifiable {
  case recommended, categories, before, payPay, after, detail
  var id: String { rawValue }
  var title: String {
    switch self {
    case .recommended: "おすすめ · Đề xuất"
    case .categories: "閲覧 · Danh mục"
    case .before: "Trước hàng PayPay"
    case .payPay: "Ảnh xem trước PayPay"
    case .after: "Sau phần PayPay"
    case .detail: "Chi tiết PayPay"
    }
  }
  var isResult: Bool { self == .before || self == .payPay || self == .after }
  var inset: CGFloat { self == .before || self == .after ? 0 : 20 }
}

struct ArtworkDestination: Identifiable {
  let id = UUID()
  let slot: Slice
  let groupID: UUID
}

extension Settings {
  // Copy just the changed artwork into the persisted snapshot. "Before" and
  // "after" share one array and a divider, so publish those together.
  func applying(_ targets: [Slice], groupID: UUID, from draft: Settings) -> Settings {
    var next = self
    if targets.contains(where: { $0.isResult }),
      let group = draft.groups.first(where: { $0.id == groupID })
    {
      if let index = groups.firstIndex(where: { $0.id == groupID }) {
        if targets.contains(.before) || targets.contains(.after) {
          next.groups[index].pictures = group.pictures
          next.groups[index].rowIndex = group.rowIndex
        }
        if targets.contains(.payPay) { next.groups[index].payPay = group.payPay }
      } else {
        // A newly created group needs its own keywords to be searchable.
        next.groups.append(group)
      }
    }
    for target in targets where !target.isResult {
      next[target, groupID] = draft[target, groupID]
    }
    return next
  }

  // Keep the insertion point from v1 when changing either side of the live row.
  subscript(_ slot: Slice, groupID: UUID) -> [Picture] {
    get {
      switch slot {
      case .recommended: return recommended ?? []
      case .categories: return categories ?? []
      case .detail: return details
      default:
        guard let group = groups.first(where: { $0.id == groupID }) else { return [] }
        let index = max(0, min(group.rowIndex, group.pictures.count))
        if slot == .before { return Array(group.pictures.prefix(index)) }
        if slot == .after { return Array(group.pictures.dropFirst(index)) }
        return group.payPay ?? []
      }
    }
    set {
      switch slot {
      case .recommended: recommended = newValue
      case .categories: categories = newValue
      case .detail: details = newValue
      default:
        guard let index = groups.firstIndex(where: { $0.id == groupID }) else { return }
        if slot == .payPay {
          groups[index].payPay = newValue
        } else {
          let before = slot == .before ? newValue : self[.before, groupID]
          let after = slot == .after ? newValue : self[.after, groupID]
          groups[index].pictures = before + after
          groups[index].rowIndex = before.count
        }
      }
    }
  }
}

struct ImportRequest: Identifiable {
  let id = UUID()
  var data: Data?
  var item: PhotosPickerItem?
  var isNewSource: Bool { data != nil || item != nil }
  var picture: Picture?
  var slot: Slice?
  var groupID: UUID?
  var frame: FrameTarget?
}

@MainActor final class ScreenshotInbox: ObservableObject {
  static let shared = ScreenshotInbox()
  @Published var pending: ImportRequest?
}

// Shortcuts supplies only the image the user passes to this action.
struct ImportStoreScreenshot: AppIntent {
  static var title: LocalizedStringResource = "Nạp ảnh vào 🟠 App Store"
  static var openAppWhenRun: Bool = true
  @Parameter(
    title: "Ảnh chụp", supportedTypeIdentifiers: ["public.image"],
    inputConnectionBehavior: .connectToPreviousIntentResult) var screenshot: IntentFile

  @MainActor func perform() async throws -> some IntentResult {
    ScreenshotInbox.shared.pending = ImportRequest(data: screenshot.data)
    return .result()
  }
}

struct Screenshot {
  let image: CGImage
  let original: Picture
  let suggestions: [Slice: CGRect]
  let foundHome: Bool
  let foundPayPay: Bool

  init(_ request: ImportRequest) async throws {
    let bytes: Data
    if let data = request.data {
      bytes = data
    } else if let item = request.item {
      guard let data = try await item.loadTransferable(type: Data.self) else {
        throw CocoaError(.fileReadCorruptFile)
      }
      bytes = data
    } else if let picture = request.picture {
      bytes = try Data(contentsOf: picture.url)
    } else {
      throw CocoaError(.fileReadUnknown)
    }
    guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
      let image = CGImageSourceCreateThumbnailAtIndex(
        source, 0,
        [
          kCGImageSourceCreateThumbnailFromImageAlways: true,
          kCGImageSourceCreateThumbnailWithTransform: true,
          kCGImageSourceThumbnailMaxPixelSize: 4096,
        ] as CFDictionary)
    else { throw CocoaError(.fileReadCorruptFile) }
    self.image = image
    var picture =
      (request.isNewSource ? nil : request.picture) ?? Picture(id: UUID(), sourceID: UUID())
    picture.width = image.width
    picture.height = image.height
    original = picture
    let layout = StoreLayout(image: image)
    suggestions = layout.rects
    foundHome = layout.foundHome
    foundPayPay = layout.foundPayPay
  }

  // Preview uses the decoded image in memory. Only a confirmed edit creates a file.
  func writeSource() throws {
    try Settings.prepareFolder()
    guard let png = UIImage(cgImage: image).pngData() else { throw CocoaError(.fileWriteUnknown) }
    try png.write(to: original.url, options: .atomic)
  }

  func picture(for rect: CGRect, id: UUID) -> Picture {
    Picture(
      id: id, top: rect.minY, bottom: 1 - rect.maxY, sourceID: original.sourceID,
      left: rect.minX, right: 1 - rect.maxX, width: image.width, height: image.height)
  }
}

// Work in approximate points, then put crop edges back into normalized source
// coordinates. The bitmap analysis never changes the saved screenshot.
private struct StoreLayout {
  var rects = [Slice: CGRect]()
  var foundHome = false
  var foundPayPay = false

  init(image: CGImage) {
    let width = image.width >= 1080 ? image.width / 3 : image.width / 2
    let w = (360...440).contains(width) ? width : 428
    let h = Int((Double(image.height) * Double(w) / Double(image.width)).rounded())
    let full = CGRect(x: 0, y: 0, width: 1, height: 1)
    for slot in Slice.allCases { rects[slot] = full }
    // Already cropped strips, landscape captures or very tall stitched images.
    guard h > w * 3 / 2, h < w * 3 else { return }
    let safe = h < 2 * w ? 20 : ([393, 402, 430, 440].contains(w) ? 59 : 47)
    let top = safe + 120
    let compact = safe + 67
    let bottom = h - (h < 2 * w ? 50 : 84)
    func region(_ start: Int, _ end: Int, inset: Double = 20) -> CGRect {
      let y = min(max(0, start), h - 16)
      return CGRect(
        x: inset / Double(w), y: Double(y) / Double(h),
        width: 1 - 2 * inset / Double(w),
        height: Double(max(16, min(h, end) - y)) / Double(h))
    }
    let (bands, contentEnd) = Self.bands(image, width: w, height: h, range: (compact + 4)..<bottom)
    let apps = bands.filter { (48...78).contains($0.count) }
    let tiles = bands.filter { $0.count > 78 && $0.lowerBound > top }
    let grid = tiles.first?.lowerBound ?? (top + 347)
    let rows = apps.filter { $0.lowerBound >= top && $0.upperBound < grid }

    // A forwarded screenshot may have been downsampled to the pixel width
    // of a different phone. Check the relative positions of rows and tiles
    // before using the nominal screen scale. A dark icon can disappear entirely.
    let matched = tiles.isEmpty ? nil : Self.threeRowList(rows, grid: grid)
    let first =
      matched?.start ?? rows.first(where: { abs($0.lowerBound - (top + 52)) < 26 })?.lowerBound
    let scale = matched?.scale ?? 1
    let bottomOfList = matched?.end ?? rows.last?.upperBound ?? (top + 270)
    foundHome = first != nil && !tiles.isEmpty && rows.count >= 2
    rects[.recommended] = region(first ?? top + 52, min(bottom, bottomOfList), inset: 20 * scale)
    // Keep the partial last row, stopping above the system tab bar.
    let homeBottom = h - Int((Double(h - bottom) * scale).rounded())
    rects[.categories] = region(
      tiles.isEmpty && first == nil ? compact : grid, homeBottom, inset: 20 * scale)

    let title = foundHome ? nil : Self.bankTitle(image, width: w, height: h, top: compact)
    let icon = title.flatMap { y in apps.first { ($0.lowerBound - 4...$0.upperBound).contains(y) } }
    foundPayPay = title != nil
    let row = icon?.lowerBound ?? title.map { max(compact, $0 - 17) } ?? (compact + 20)
    let rowEnd = icon?.upperBound ?? row + 60
    let next = apps.first { $0.lowerBound > rowEnd + 90 }
    // Leave out blank space below the final result, without cutting off a
    // gallery that continues behind the system tab bar.
    let end = contentEnd > rowEnd + 80 ? min(contentEnd + 5, bottom) : bottom
    let limit = min(end, (next?.lowerBound ?? end + 20) - 20)
    rects[.before] = region(compact, row > compact + 40 ? row - 20 : bottom, inset: 0)
    rects[.payPay] = region(min(rowEnd + 11, bottom - 24), limit)
    rects[.after] = region(next.map { $0.lowerBound - 20 } ?? compact, bottom, inset: 0)
    rects[.detail] = region(safe + 175, bottom)
  }

  private static func threeRowList(_ rows: [Range<Int>], grid: Int)
    -> (start: Int, end: Int, scale: Double)?
  {
    guard rows.count >= 2, let first = rows.first else { return nil }
    // In points, the list spans 218 and the heading below it takes 77.
    // Require at least two icon matches at the same row pitch.
    let start = first.lowerBound
    let ratio = Double(grid - start) / 295
    guard (0.8...1.23).contains(ratio) else { return nil }
    let scale = abs(ratio - 1) < 0.025 ? 1 : ratio
    func icon(at index: Int) -> Range<Int>? {
      let y = Double(start) + 78 * scale * Double(index)
      return rows.first {
        abs(Double($0.lowerBound) - y) <= 5 && abs(Double($0.count) - 62 * scale) <= 6
      }
    }
    let last = icon(at: 2)
    guard icon(at: 0) != nil, icon(at: 1) != nil || last != nil else { return nil }
    let end = last?.upperBound ?? (start + Int((218 * scale).rounded()))
    return (start, end, scale)
  }

  // Icon and category backgrounds form solid vertical runs near the left
  // margin. Ignore section labels, thin dividers, and the right scroll indicator.
  static func bands(_ image: CGImage, width: Int, height: Int, range: Range<Int>) -> (
    [Range<Int>], Int
  ) {
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    return pixels.withUnsafeMutableBytes { bytes in
      guard
        let ctx = CGContext(
          data: bytes.baseAddress, width: width, height: height,
          bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
      else { return ([], range.upperBound) }
      ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
      var result = [Range<Int>]()
      var start: Int?
      for y in range {
        let background = (y * width + 10) * 4
        var count = 0
        for x in 33..<69 {
          let offset = (y * width + x) * 4
          if (0..<3).contains(where: {
            abs(Int(bytes[offset + $0]) - Int(bytes[background + $0])) > 16
          }) {
            count += 1
          }
        }
        if count >= 18 {
          if start == nil { start = y }
        } else if let from = start {
          if y - from > 35 { result.append(from..<y) }
          start = nil
        }
      }
      if let start, range.upperBound - start > 35 { result.append(start..<range.upperBound) }
      let lastRow = range.reversed().first { y in
        let background = (y * width + 10) * 4
        var active = 0
        for x in stride(from: 21, to: width - 21, by: 4) {
          let i = (y * width + x) * 4
          if (0..<3).contains(where: { abs(Int(bytes[i + $0]) - Int(bytes[background + $0])) > 12 })
          {
            active += 1
          }
          if active > 6 { return true }
        }
        return false
      }
      return (result, lastRow ?? range.upperBound)
    }
  }

  static func bankTitle(_ image: CGImage, width: Int, height: Int, top: Int) -> Int? {
    let request = VNRecognizeTextRequest()
    request.recognitionLanguages = ["ja-JP", "en-US"]
    request.usesLanguageCorrection = false
    try? VNImageRequestHandler(cgImage: image).perform([request])
    for item in request.results ?? [] {
      let box = item.boundingBox
      let y = Int((1 - box.midY) * Double(height))
      guard y > top, (65...140).contains(Int(box.minX * Double(width))),
        let text = item.topCandidates(1).first?.string
      else { continue }
      let key = ResultGroup.key(text)
      if ["paypay銀行", "paypaybank", "ペイペイ銀行"].contains(where: key.hasPrefix) {
        return y
      }
    }
    return nil
  }
}
