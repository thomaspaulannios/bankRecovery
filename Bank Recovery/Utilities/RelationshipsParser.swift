//
//  RelationshipsParser.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//

import Foundation


public final class RelationshipsParser:
    NSObject, XMLParserDelegate {

    struct Relationship {
        let target: String
        let external: Bool
    }

    private var relationships: [String: Relationship] = [:]

    static func parse(
        _ data: Data
    ) throws -> [String: Relationship] {

        let delegate = RelationshipsParser()

        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldResolveExternalEntities = false

        guard parser.parse() else {
            throw XLSXReader.ReaderError.invalidXML(
                "workbook.xml.rels"
            )
        }

        return delegate.relationships
    }

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes: [String: String]
    ) {

        guard elementName == "Relationship",
              let id = attributes["Id"],
              let target = attributes["Target"] else {
            return
        }

        relationships[id] = Relationship(
            target: target,
            external: attributes["TargetMode"] == "External"
        )
    }
}
