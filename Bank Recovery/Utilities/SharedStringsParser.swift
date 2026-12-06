//
//  SharedStringsParser.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//

import Foundation


public final class SharedStringsParser:
    NSObject, XMLParserDelegate {

    private var strings: [String] = []
    private var currentString = ""

    private var insideString = false
    private var insideText = false

    static func parse(_ data: Data) throws -> [String] {

        let delegate = SharedStringsParser()

        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldResolveExternalEntities = false

        guard parser.parse() else {
            throw XLSXReader.ReaderError.invalidXML(
                "sharedStrings.xml"
            )
        }

        return delegate.strings
    }

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String]
    ) {

        switch elementName {
        case "si":
            insideString = true
            currentString = ""

        case "t":
            if insideString {
                insideText = true
            }

        default:
            break
        }
    }

    public func parser(
        _ parser: XMLParser,
        foundCharacters string: String
    ) {

        if insideString && insideText {
            currentString += string
        }
    }

    public func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {

        switch elementName {
        case "t":
            insideText = false

        case "si":
            strings.append(currentString)
            insideString = false

        default:
            break
        }
    }
}
