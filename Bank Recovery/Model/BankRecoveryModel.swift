struct BankRecoveryModel: Codable, Identifiable, Sendable {

    // MARK: - Required Parameters

    var slNo: Int

    var id: Int {
        accountNumber
    }

    var schemeDesc: SchemeDesc?
    var accountNumber: Int
    var name: String
    var phoneNum: Int

    // MARK: - Optional Parameters

    var issueDate: String?
    var loanAmount: Double?
    var prncplOvd: Double?
    var interestDue: Double?
    var npaAmount: Double?

    var npaClass: NPAClass?
    var npaType: NPAType?

    var ordinaryNotice: String?

    // MARK: - Recovery Actions

    var rr: RRModel?
    var arc: ARCModel?
    var sarfaesi: SARFAESIModel?

    var otherActions: String?
}
