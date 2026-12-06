//
//  XLSXArchive.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//

import Foundation


public struct XLSXArchive {

    private let data: Data

    private struct Entry {
        let name: String
        let method: UInt16
        let compressedSize: Int
        let uncompressedSize: Int
        let localOffset: Int
        let flags: UInt16
    }

    public init(data: Data) {
        self.data = data
    }

    func extractAll() throws -> [String: Data] {

        let entries = try centralDirectory()

        var files: [String: Data] = [:]

        for entry in entries {

            if entry.name.hasSuffix("/") {
                continue
            }

            files[entry.name] = try extract(entry)
        }

        return files
    }

    private func centralDirectory() throws -> [Entry] {

        let signature: UInt32 = 0x06054b50

        guard data.count >= 22 else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        let searchStart = max(0, data.count - 65557)

        var endOffset: Int?

        for offset in stride(
            from: data.count - 22,
            through: searchStart,
            by: -1
        ) {

            if data.uint32(offset) == signature {
                endOffset = offset
                break
            }
        }

        guard let end = endOffset else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        let disk = data.uint16(end + 4)
        let directoryDisk = data.uint16(end + 6)
        let diskEntries = data.uint16(end + 8)
        let totalEntries = data.uint16(end + 10)

        let directorySize = data.uint32(end + 12)
        let directoryOffset = data.uint32(end + 16)

        guard disk == 0,
              directoryDisk == 0,
              diskEntries == totalEntries else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        guard totalEntries != UInt16.max,
              directorySize != UInt32.max,
              directoryOffset != UInt32.max else {
            throw XLSXReader.ReaderError.unsupportedZIP64
        }

        let start = Int(directoryOffset)
        let size = Int(directorySize)

        guard start >= 0,
              size >= 0,
              start <= data.count,
              size <= data.count - start else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        var entries: [Entry] = []
        var offset = start

        for _ in 0..<Int(totalEntries) {

            guard data.uint32(offset) == 0x02014b50 else {
                throw XLSXReader.ReaderError.invalidZIP
            }

            let flags = data.uint16(offset + 8)
            let method = data.uint16(offset + 10)

            let compressed = data.uint32(offset + 20)
            let uncompressed = data.uint32(offset + 24)

            let nameLength = Int(data.uint16(offset + 28))
            let extraLength = Int(data.uint16(offset + 30))
            let commentLength = Int(data.uint16(offset + 32))

            let localOffset = data.uint32(offset + 42)

            guard compressed != UInt32.max,
                  uncompressed != UInt32.max,
                  localOffset != UInt32.max else {
                throw XLSXReader.ReaderError.unsupportedZIP64
            }

            let nameStart = offset + 46

            let nextOffset = nameStart
                + nameLength
                + extraLength
                + commentLength

            guard nextOffset <= start + size,
                  nextOffset <= data.count else {
                throw XLSXReader.ReaderError.invalidZIP
            }

            let nameData = data.subdata(
                in: nameStart..<(nameStart + nameLength)
            )

            let name = String(
                decoding: nameData,
                as: UTF8.self
            )

            entries.append(
                Entry(
                    name: name,
                    method: method,
                    compressedSize: Int(compressed),
                    uncompressedSize: Int(uncompressed),
                    localOffset: Int(localOffset),
                    flags: flags
                )
            )

            offset = nextOffset
        }

        return entries
    }

    private func extract(_ entry: Entry) throws -> Data {

        guard entry.flags & 1 == 0 else {
            throw XLSXReader.ReaderError.encryptedFile
        }

        let offset = entry.localOffset

        guard data.uint32(offset) == 0x04034b50 else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        let nameLength = Int(data.uint16(offset + 26))
        let extraLength = Int(data.uint16(offset + 28))

        let contentStart = offset + 30
            + nameLength
            + extraLength

        guard contentStart >= 0,
              contentStart <= data.count,
              entry.compressedSize <= data.count - contentStart else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        let contentEnd = contentStart + entry.compressedSize

        let compressedData = data.subdata(
            in: contentStart..<contentEnd
        )

        switch entry.method {

        case 0:
            guard compressedData.count == entry.uncompressedSize else {
                throw XLSXReader.ReaderError.invalidZIP
            }
            return compressedData

        case 8:
            return try decompress(
                compressedData,
                expectedSize: entry.uncompressedSize,
                name: entry.name
            )

        default:
            throw XLSXReader.ReaderError.unsupportedCompression(
                entry.method
            )
        }
    }

    private func decompress(
        _ input: Data,
        expectedSize: Int,
        name: String
    ) throws -> Data {

        guard expectedSize >= 0 else {
            throw XLSXReader.ReaderError.invalidZIP
        }

        var output = Data(count: max(expectedSize, 1))
        var actualSize = 0

        let status = input.withUnsafeBytes { inputBuffer in

            output.withUnsafeMutableBytes { outputBuffer in

                guard let source = inputBuffer.baseAddress?
                    .assumingMemoryBound(to: UInt8.self),
                      let destination = outputBuffer.baseAddress?
                    .assumingMemoryBound(to: UInt8.self) else {
                    return -1
                }

                return Int(xlsx_inflate_raw(
                    source,
                    input.count,
                    destination,
                    outputBuffer.count,
                    &actualSize
                ))
            }
        }

        guard status == 0,
              actualSize == expectedSize else {
            throw XLSXReader.ReaderError.decompressionFailed(name)
        }

        return Data(output.prefix(actualSize))
    }
}

private extension Data {

    func uint16(_ offset: Int) -> UInt16 {

        guard offset >= 0, offset + 2 <= count else {
            return 0
        }

        return withUnsafeBytes { buffer in
            let bytes = buffer.bindMemory(to: UInt8.self)

            return UInt16(bytes[offset])
                | (UInt16(bytes[offset + 1]) << 8)
        }
    }

    func uint32(_ offset: Int) -> UInt32 {

        guard offset >= 0, offset + 4 <= count else {
            return 0
        }

        return withUnsafeBytes { buffer in
            let bytes = buffer.bindMemory(to: UInt8.self)

            return UInt32(bytes[offset])
                | (UInt32(bytes[offset + 1]) << 8)
                | (UInt32(bytes[offset + 2]) << 16)
                | (UInt32(bytes[offset + 3]) << 24)
        }
    }
}
