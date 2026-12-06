//
//  SARFAESIModel.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//


struct SARFAESIModel: Codable, Sendable {

    var regNoticeSARFAESI: String?
    var sarfaesi13_2: String?
    var sarfaesi13_4: String?
    var sarfPub: String?
    var sarfCJM: String?
    var sarfEviction: String?
    var sarfValuation: String?
    var sarfPrice: String?
    var sarfSale1: String?
    var sarfSale2: String?
    var sarfSale3: String?
}