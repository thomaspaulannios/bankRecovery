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
                schemeDesc: SchemeDesc(rawValue: schemeDesc.uppercased()),
                accountNumber: accountNumber,
                name: name,
                phoneNum: phoneNum,

                // MARK: Basic Details

                issueDate: excelDateString(row, 5),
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
            regNoticeRR: excelDateString(row, 13),
            rrNumber: string(row, 14),
            rrDate: excelDateString(row, 15)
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
            regNoticeARC: excelDateString(row, 16),
            arcNumber: integer(row, 17),
            arcDate: excelDateString(row, 18),
            arcAward: excelDateString(row, 19),
            epFiling: excelDateString(row, 20),
            epSale: excelDateString(row, 21)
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
            regNoticeSARFAESI: excelDateString(row, 22),
            sarfaesi13_2: excelDateString(row, 23),
            sarfaesi13_4: excelDateString(row, 24),
            sarfPub: excelDateString(row, 25),
            sarfCJM: excelDateString(row, 26),
            sarfEviction: excelDateString(row, 27),
            sarfValuation: excelDateString(row, 28),
            sarfPrice: excelDateString(row, 29),
            sarfSale1: excelDateString(row, 30),
            sarfSale2: excelDateString(row, 31),
            sarfSale3: excelDateString(row, 32)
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

    private static func excelDateString(
        _ row: [String],
        _ index: Int
    ) -> String? {
        guard let value = string(row, index) else {
            return nil
        }

        guard let serial = Double(value) else {
            return value
        }

        // Excel's 1900 date system includes a fictitious leap day at serial 60.
        let adjustedDays = serial - 25_569 + (serial < 60 ? 1 : 0)
        let date = Date(timeIntervalSince1970: adjustedDays * 86_400)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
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
