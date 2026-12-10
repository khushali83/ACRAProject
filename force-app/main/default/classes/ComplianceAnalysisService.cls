public with sharing class ComplianceAnalysisService {

    public static List<Compliance_Check__c> getChecksByContract(Id contractId) {
        if (contractId == null) {
            return new List<Compliance_Check__c>();
        }

        return [
            SELECT Id, Contract__c, Compliance_Type__c, Requirement__c,
                   Result__c, Severity__c, Evidence__c, AI_Findings__c,
                   Checked_Date__c, Review_Notes__c, Reviewed_By__c
            FROM Compliance_Check__c
            WHERE Contract__c = :contractId
            ORDER BY CreatedDate DESC
        ];
    }

    public static Integer getFailureCount(Id contractId) {
        if (contractId == null) return 0;

        return [
            SELECT COUNT()
            FROM Compliance_Check__c
            WHERE Contract__c = :contractId
            AND Result__c = 'Failed'
        ];
    }
}