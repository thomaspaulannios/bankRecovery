//
//  WorksheetParser.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//

import Foundation


public final class WorksheetParser:
    NSObject, XMLParserDelegate {

    private let sharedStrings: [String]

    private var rows: [Int: [Int: String]] = [:]

    private var rowIndex = 0
    private var nextRowIndex = 0
    private var nextColumnIndex = 0

    private var currentRow: [Int: String] = [:]

    private var cellReference = ""
    private var cellType = ""

    private var cellValue = ""
    private var inlineValue = ""

    private var readingValue = false
    private var readingInlineText = false

    init(sharedStrings: [String]) {
        self.sharedStrings = sharedStrings
    }

    static func parse(
        _ data: Data,
        sharedStrings: [String]
    ) throws -> [[String]] {

        let delegate = WorksheetParser(
            sharedStrings: sharedStrings
        )

        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldResolveExternalEntities = false

        guard parser.parse() else {
            throw XLSXReader.ReaderError.invalidXML(
                "worksheet.xml"
            )
        }

        return delegate.convertRows()
    }

    // MARK: Start Element

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes: [String: String]
    ) {

        switch elementName {

        case "row":

            rowIndex = max(
                0,
                (Int(attributes["r"] ?? "") ?? nextRowIndex + 1) - 1
            )

            currentRow = [:]
            nextColumnIndex = 0

        case "c":

            cellReference = attributes["r"] ?? ""
            cellType = attributes["t"] ?? ""

            cellValue = ""
            inlineValue = ""

        case "v":
            readingValue = true

        case "t":
            if cellType == "inlineStr" {
                readingInlineText = true
            }

        default:
            break
        }
    }

    // MARK: Characters

    public func parser(
        _ parser: XMLParser,
        foundCharacters string: String
    ) {

        if readingValue {
            cellValue += string
        }

        if readingInlineText {
            inlineValue += string
        }
    }

    // MARK: End Element

    public func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {

        switch elementName {

        case "v":
            readingValue = false

        case "t":
            readingInlineText = false

        case "c":
            storeCell()

        case "row":
            rows[rowIndex] = currentRow
            nextRowIndex = rowIndex + 1

        default:
            break
        }
    }

    // MARK: Store Cell

    private func storeCell() {

        let column = Self.columnIndex(cellReference)
            ?? nextColumnIndex

        let value: String

        switch cellType {

        case "s":
            if let index = Int(cellValue),
               sharedStrings.indices.contains(index) {
                value = sharedStrings[index]
            } else {
                value = cellValue
            }

        case "inlineStr":
            value = inlineValue

        case "b":
            value = cellValue == "1" ? "TRUE" : "FALSE"

        default:
            // Numeric, formula cached values, strings and errors.
            value = cellValue
        }

        currentRow[column] = value
        nextColumnIndex = column + 1
    }

    // MARK: Convert Rows

    private func convertRows() -> [[String]] {

        guard let maximumRow = rows.keys.max() else {
            return []
        }

        return (0...maximumRow).map { rowNumber in

            guard let cells = rows[rowNumber],
                  let maximumColumn = cells.keys.max() else {
                return []
            }

            return (0...maximumColumn).map { column in
                cells[column] ?? ""
            }
        }
    }

    // MARK: Excel Column Reference

    private static func columnIndex(
        _ reference: String
    ) -> Int? {

        let letters = reference.prefix {
            $0.isLetter
        }

        guard !letters.isEmpty else {
            return nil
        }

        var result = 0

        for character in letters.uppercased().unicodeScalars {

            guard character.value >= 65,
                  character.value <= 90 else {
                return nil
            }

            result = result * 26
                + Int(character.value - 64)
        }

        return result - 1
    }
}
