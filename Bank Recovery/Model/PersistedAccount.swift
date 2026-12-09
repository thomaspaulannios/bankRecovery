import Foundation
import SwiftData

@Model
final class PersistedAccount {
    // Required fields (matching BankRecoveryModel)
    var slNo: Int
    var accountNumber: Int
    var schemeDesc: String
    var name: String
    var phoneNum: Int

    // Optional fields
    var issueDate: String?
    var loanAmount: Double?
    var prncplOvd: Double?
    var interestDue: Double?
    var npaAmount: Double?

    // Enums stored as raw values for reliable round-tripping
    var npaClassRaw: String?
    var npaTypeRaw: String?

    var ordinaryNotice: String?

    // Nested recovery actions encoded as JSON (types are Codable)
    var rrJSON: Data?
    var arcJSON: Data?
    var sarfaesiJSON: Data?

    var otherActions: String?

    // Computed helpers to get/set enums safely
    var npaClassEnum: NPAClass? {
        get { npaClassRaw.flatMap(NPAClass.init(rawValue:)) }
        set { npaClassRaw = newValue?.rawValue }
    }

    var npaTypeEnum: NPAType? {
        get { npaTypeRaw.flatMap(NPAType.init(rawValue:)) }
        set { npaTypeRaw = newValue?.rawValue }
    }

    init(slNo: Int, accountNumber: Int, schemeDesc: String, name: String, phoneNum: Int) {
        self.slNo = slNo
        self.accountNumber = accountNumber
        self.schemeDesc = schemeDesc
        self.name = name
        self.phoneNum = phoneNum
    }
}

extension PersistedAccount {
    // MARK: - Mapping from domain
    convenience init(from model: BankRecoveryModel) {
        self.init(
            slNo: model.slNo,
            accountNumber: model.accountNumber,
            schemeDesc: model.schemeDesc?.rawValue ?? "",
            name: model.name,
            phoneNum: model.phoneNum
        )
        self.issueDate = model.issueDate
        self.loanAmount = model.loanAmount
        self.prncplOvd = model.prncplOvd
        self.interestDue = model.interestDue
        self.npaAmount = model.npaAmount
        self.npaClassEnum = model.npaClass
        self.npaTypeEnum = model.npaType
        self.ordinaryNotice = model.ordinaryNotice
        self.otherActions = model.otherActions
        self.rrJSON = try? JSONEncoder().encode(model.rr)
        self.arcJSON = try? JSONEncoder().encode(model.arc)
        self.sarfaesiJSON = try? JSONEncoder().encode(model.sarfaesi)
    }

    func update(from model: BankRecoveryModel) {
        self.slNo = model.slNo
        self.schemeDesc = model.schemeDesc?.rawValue ?? ""
        self.name = model.name
        self.phoneNum = model.phoneNum
        self.issueDate = model.issueDate
        self.loanAmount = model.loanAmount
        self.prncplOvd = model.prncplOvd
        self.interestDue = model.interestDue
        self.npaAmount = model.npaAmount
        self.npaClassEnum = model.npaClass
        self.npaTypeEnum = model.npaType
        self.ordinaryNotice = model.ordinaryNotice
        self.otherActions = model.otherActions
        self.rrJSON = try? JSONEncoder().encode(model.rr)
        self.arcJSON = try? JSONEncoder().encode(model.arc)
        self.sarfaesiJSON = try? JSONEncoder().encode(model.sarfaesi)
    }

    // MARK: - Mapping to domain
    func toDomain() -> BankRecoveryModel {
        var model = BankRecoveryModel(
            slNo: self.slNo,
            schemeDesc: SchemeDesc(rawValue: self.schemeDesc),
            accountNumber: self.accountNumber,
            name: self.name,
            phoneNum: self.phoneNum
        )
        model.issueDate = self.issueDate
        model.loanAmount = self.loanAmount
        model.prncplOvd = self.prncplOvd
        model.interestDue = self.interestDue
        model.npaAmount = self.npaAmount
        model.npaClass = self.npaClassEnum
        model.npaType = self.npaTypeEnum
        model.ordinaryNotice = self.ordinaryNotice
        model.otherActions = self.otherActions
        if let rrJSON { model.rr = try? JSONDecoder().decode(RRModel.self, from: rrJSON) }
        if let arcJSON { model.arc = try? JSONDecoder().decode(ARCModel.self, from: arcJSON) }
        if let sarfaesiJSON { model.sarfaesi = try? JSONDecoder().decode(SARFAESIModel.self, from: sarfaesiJSON) }
        return model
    }
}
