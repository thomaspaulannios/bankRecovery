//
//  WorkbookParser.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//

import Foundation


public final class WorkbookParser:
    NSObject, XMLParserDelegate {

    struct SheetInfo {
        let name: String
        let relationshipID: String
    }

    private var sheets: [SheetInfo] = []

    static func parse(_ data: Data) throws -> [SheetInfo] {

        let delegate = WorkbookParser()

        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldResolveExternalEntities = false

        guard parser.parse() else {
            throw XLSXReader.ReaderError.invalidXML(
                "workbook.xml"
            )
        }

        return delegate.sheets
    }

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes: [String: String]
    ) {

        guard elementName == "sheet" else {
            return
        }

        guard let relationshipID = attributes.first(
            where: { $0.key == "r:id" || $0.key == "id" }
        )?.value else {
            return
        }

        sheets.append(
            SheetInfo(
                name: attributes["name"] ?? "Sheet",
                relationshipID: relationshipID
            )
        )
    }
}
