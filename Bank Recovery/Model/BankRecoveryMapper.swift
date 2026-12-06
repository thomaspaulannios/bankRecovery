//
//  BankRecoveryMapper.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//



import Foundation

enum BankRecoveryMapper {

    // MARK: - Public Mapping

    static func map(_ rows: [[String]]) -> [BankRecoveryModel] {

        // Skip Excel header row
        return rows.dropFirst().compactMap { row in

            guard let accountNumber = integer(row, 2),
                  let slNo = integer(row, 0),
                  let schemeDesc = string(row, 1),
                  let name = string(row, 3),
                  let phoneNum = integer(row, 4) else {
                return nil
            }

            return BankRecoveryModel(

                // MARK: Required

                slNo: slNo,
                schemeDesc: schemeDesc,
                accountNumber: accountNumber,
                name: name,
                phoneNum: phoneNum,

                // MARK: Basic Details

                issueDate: string(row, 5),
                loanAmount: double(row, 6),
                prncplOvd: double(row, 7),
                interestDue: double(row, 8),
                npaAmount: double(row, 9),

                // MARK: NPA

                npaClass: npaClass(row, 10),
                npaType: npaType(row, 11),

                ordinaryNotice: string(row, 12),

                // MARK: Recovery Actions

                rr: mapRR(row),
                arc: mapARC(row),
                sarfaesi: mapSARFAESI(row),

                otherActions: string(row, 33)
            )
        }
    }

    // MARK: - RR Mapping

    private static func mapRR(_ row: [String]) -> RRModel? {

        let model = RRModel(
            regNoticeRR: string(row, 13),
            rrNumber: string(row, 14),
            rrDate: string(row, 15)
        )

        guard model.regNoticeRR != nil ||
              model.rrNumber != nil ||
              model.rrDate != nil else {
            return nil
        }

        return model
    }

    // MARK: - ARC Mapping

    private static func mapARC(_ row: [String]) -> ARCModel? {

        let model = ARCModel(
            regNoticeARC: string(row, 16),
            arcNumber: integer(row, 17),
            arcDate: string(row, 18),
            arcAward: string(row, 19),
            epFiling: string(row, 20),
            epSale: string(row, 21)
        )

        guard model.regNoticeARC != nil ||
              model.arcNumber != nil ||
              model.arcDate != nil ||
              model.arcAward != nil ||
              model.epFiling != nil ||
              model.epSale != nil else {
            return nil
        }

        return model
    }

    // MARK: - SARFAESI Mapping

    private static func mapSARFAESI(
        _ row: [String]
    ) -> SARFAESIModel? {

        let model = SARFAESIModel(
            regNoticeSARFAESI: string(row, 22),
            sarfaesi13_2: string(row, 23),
            sarfaesi13_4: string(row, 24),
            sarfPub: string(row, 25),
            sarfCJM: string(row, 26),
            sarfEviction: string(row, 27),
            sarfValuation: string(row, 28),
            sarfPrice: string(row, 29),
            sarfSale1: string(row, 30),
            sarfSale2: string(row, 31),
            sarfSale3: string(row, 32)
        )

        guard model.regNoticeSARFAESI != nil ||
              model.sarfaesi13_2 != nil ||
              model.sarfaesi13_4 != nil ||
              model.sarfPub != nil ||
              model.sarfCJM != nil ||
              model.sarfEviction != nil ||
              model.sarfValuation != nil ||
              model.sarfPrice != nil ||
              model.sarfSale1 != nil ||
              model.sarfSale2 != nil ||
              model.sarfSale3 != nil else {
            return nil
        }

        return model
    }

    // MARK: - NPA Mapping

    private static func npaClass(
        _ row: [String],
        _ index: Int
    ) -> NPAClass? {

        guard let value = string(row, index) else {
            return nil
        }

        return NPAClass(rawValue: value.uppercased())
    }

    private static func npaType(
        _ row: [String],
        _ index: Int
    ) -> NPAType? {

        guard let value = string(row, index) else {
            return nil
        }

        return NPAType(rawValue: value.uppercased())
    }

    // MARK: - Value Conversion

    private static func string(
        _ row: [String],
        _ index: Int
    ) -> String? {

        guard row.indices.contains(index) else {
            return nil
        }

        let value = row[index]
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return value.isEmpty ? nil : value
    }

    private static func integer(
        _ row: [String],
        _ index: Int
    ) -> Int? {

        guard let value = string(row, index) else {
            return nil
        }

        let normalized = value.replacingOccurrences(
            of: ",",
            with: ""
        )

        return Int(normalized)
    }

    private static func double(
        _ row: [String],
        _ index: Int
    ) -> Double? {

        guard let value = string(row, index) else {
            return nil
        }

        let normalized = value.replacingOccurrences(
            of: ",",
            with: ""
        )

        return Double(normalized)
    }
}
