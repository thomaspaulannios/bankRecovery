//
//  XLSXReader.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//


import Foundation

enum XLSXReader {

    struct Workbook {
        let sheets: [Sheet]
    }

    struct Sheet {
        let name: String
        let rows: [[String]]
    }

    enum ReaderError: LocalizedError {
        case invalidZIP
        case invalidXML(String)
        case missingFile(String)
        case unsupportedCompression(UInt16)
        case encryptedFile
        case decompressionFailed(String)
        case unsupportedZIP64

        var errorDescription: String? {
            switch self {
            case .invalidZIP:
                return "Invalid XLSX ZIP archive."
            case .invalidXML(let file):
                return "Unable to parse \(file)."
            case .missingFile(let file):
                return "Missing file: \(file)."
            case .unsupportedCompression(let method):
                return "Unsupported compression: \(method)."
            case .encryptedFile:
                return "Encrypted workbooks are not supported."
            case .decompressionFailed(let file):
                return "Unable to decompress \(file)."
            case .unsupportedZIP64:
                return "ZIP64 is not supported."
            }
        }
    }

    static func read(url: URL) throws -> Workbook {

        let data = try Data(contentsOf: url)

        // 1. Extract ZIP entries.
        let archive = try XLSXArchive(data: data)
        let files = try archive.extractAll()

        // 2. Shared strings (optional).
        let sharedStrings: [String]

        if let stringData = files["xl/sharedStrings.xml"] {
            sharedStrings = try SharedStringsParser.parse(stringData)
        } else {
            sharedStrings = []
        }

        // 3. Workbook.
        let workbookData = try required(
            "xl/workbook.xml",
            files: files
        )

        let workbookSheets = try WorkbookParser.parse(workbookData)

        // 4. Relationships.
        let relationshipData = try required(
            "xl/_rels/workbook.xml.rels",
            files: files
        )

        let relationships = try RelationshipsParser.parse(
            relationshipData
        )

        // 5. Parse worksheets.
        var sheets: [Sheet] = []

        for item in workbookSheets {

            guard let relationship = relationships[item.relationshipID] else {
                throw ReaderError.missingFile(item.relationshipID)
            }

            if relationship.external {
                continue
            }

            let path = resolveWorksheetPath(relationship.target)

            let worksheetData = try required(
                path,
                files: files
            )

            let rows = try WorksheetParser.parse(
                worksheetData,
                sharedStrings: sharedStrings
            )

            sheets.append(
                Sheet(name: item.name, rows: rows)
            )
        }

        return Workbook(sheets: sheets)
    }

    private static func required(
        _ path: String,
        files: [String: Data]
    ) throws -> Data {

        guard let data = files[path] else {
            throw ReaderError.missingFile(path)
        }

        return data
    }

    private static func resolveWorksheetPath(
        _ target: String
    ) -> String {

        let path = target.hasPrefix("/")
            ? String(target.dropFirst())
            : "xl/" + target

        var components: [String] = []

        for part in path.split(separator: "/") {

            switch part {
            case ".":
                continue

            case "..":
                if !components.isEmpty {
                    components.removeLast()
                }

            default:
                components.append(String(part))
            }
        }

        return components.joined(separator: "/")
    }
}